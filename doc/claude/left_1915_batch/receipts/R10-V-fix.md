# R10-V: the Waveform Viewer's X and Y windows: Shared X beside the user's own strip; a typed X kept at a run; a Y zoom given up at Ctrl-R onto another analysis; no `u` leaves the X kind or a row of another analysis (issues 2082 to 2086)

Builder of item V of the tenth round, 8 and 9 December 2026. Copy `/home/analog/g10v` (a linked
worktree, detached at `70c93099c`), nothing committed. Probes, logs and pictures:
`/home/analog/gbs15/R10/V/`. All five issue numbers are used.

**Procs changed** (`src/wave_viewer.tcl` only; no C function, no other source file but the quiz
bank), as they stand after the last pass:

- `wviewer::shared_graphs` (2082: one condition), `wviewer::sharedx_keep` (2082: one condition)
- `wviewer::sw_stored_apply` (2083: one condition: a strip whose kind the user set and that the
  plot does not fill keeps the X it stores)
- `wviewer::strips_follow` (2083: it takes no window from a strip whose kind the user set; 2084:
  a stored Y nobody typed goes where a strip follows)
- `wviewer::run_follow` (2084: its `drop` block: no Y is carried from the screen onto a strip
  that follows; 2085: it notes the analysis of the follow, `followst`)
- `wviewer::follow_moved` (2085: two calls of `wviewer::hist_follow`, one where the strips are
  owed the follow and one where nothing was shown)
- `wviewer::history_step` (2086: two statements: what has no curve before the step goes in, and
  the call of `wviewer::step_rows` after `wviewer::state_apply`)
- `wviewer::forget` (one word: the window's note `followst` goes with it)

**Procs added**: `wviewer::step_follow` (pure), `wviewer::stack_follow` (pure),
`wviewer::hist_follow` (2085); `wviewer::step_rows` (2086). Not changed, though the brief's plan
named them: `wviewer::view_keep`, `wviewer::view_align`, `wviewer::xkind_user_strips`,
`wviewer::replace_step_kind`.

**This receipt says the state after the last pass.** Three passes made it: the first cut; the
repair pass (`## Repair pass`: R1, R2 and R4 of it stand, its R3 was taken out again); the last
pass (`## Last pass`, at the end).

## What is built

Each card's "Today" was measured first on the code before my change (the copy's own Tcl at
`70c93099c`, kept as a share directory: `/home/analog/gbs15/R10/V/pre_src`, links to `src/` with
`git show HEAD:src/wave_viewer.tcl` in place), on the suites' fixture with the real viewer, real
keys and a real right-button box (`m1.tcl`, `m2.tcl`; records `logs/m1_b.txt`, `logs/m2_b.txt`,
against `logs/m1_a.txt`, `logs/m2_a.txt`). All five are right as written:

| card | before (fixture) | now |
|---|---|---|
| 2082 Shared X, the user's strip first | after Ctrl-R onto AC every strip `-9 .. -8`, a new strip too | the strips that follow and the new strip `0 .. 6`; the user's own keeps `-9 .. -8` |
| 2083 typed X on the user's strip | after the transient's run `-9.602 .. -8`, the range gone from the model | `-9 .. -8`, still stored |
| 2084 Y zoom | after Ctrl-R onto the transient the box's Y `0.2808 .. 0.5397` on the first strip | `0 .. 1`, the picture of a reload with no zoom |
| 2085 two `u` | the first `u`: every strip logarithmic, `-9.602 .. -8`; the second stays so | linear `0 .. 1e-08` at both; the status line says the press showed nothing |
| 2086 `u` after a reload | `acv` (`vf(lp)`) back in the legend, drawn from the transient, cell `no curve` | not drawn; the reload's line said; cells `no curve` |

**2082** (`hold`). `wviewer::shared_graphs` draws every strip with the first strip's X window;
it now skips a strip whose kind the user did not set when the first strip's kind is the user's
(`xkindby user`), and `wviewer::sharedx_keep` (the toggle; `u` and `U` through
`wviewer::state_apply`) has the same condition. Nothing is stored anew.

**2083** (`keep`). The range was blanked by `wviewer::sw_stored_apply` (the model's half of a
run's plot under Replace: a strip that takes no stored view back loses its stored X). A strip
whose kind the user set AND that the plot does not fill (it holds none of ASE-L's own traces) is
now left out of that; the strip the plot fills is blanked as before, and
`wviewer::strips_follow` takes no window from a strip whose kind the user set.

**2084** (`fit`). Two places, both needed (measured with a trace on every rebuild, `m3.tcl`,
`logs/m3_b.txt`): the box zoom is on the screen, the load of Ctrl-R carries its Y, and
`wviewer::run_follow` carried it once more; and a window a strip STORES without anybody typing
it (the wheel's pan, the fold of a move or a marker) kept its Y in `wviewer::strips_follow`. Now
a strip that follows takes no Y from the screen (a typed Y it stores is what it shows again,
also under a box zoom made over it), and a stored Y goes unless it is the typed one
(`wviewer::ytyped_is`).

**2085** (`both`). At the load that brings another analysis (`wviewer::follow_moved`, when
`wviewer::follow_due`) the steps of both lists follow by the strips' own rule
(`wviewer::hist_follow` over `wviewer::step_follow`): of the tab shown and of every tab that is
not (their steps are in the tab records); and with nothing shown at the load too, unless the
follow before was on the analysis now in view. `wviewer::history_step` itself is not changed for
this issue: a step taken after the load comes back as it was taken. A first cut that decided at each
`u` was withdrawn: it turned linear every logarithmic strip that carries no mark of the user's
(ten rows of `test_wave_empty_strip_and_undo_1945` and three of
`test_wave_axis_undo_and_follow_1971` went red on it: fixtures that draw a Bode plot over data
that is no AC result, and the same would happen to a state saved before the mark existed).

**2086** (`rule`). `wviewer::step_rows`, called by `wviewer::history_step` after
`wviewer::state_apply`, asks issue 2021's rule as `wviewer::reload` does and writes none:
`ase::ui::reload_refuse` (first with nothing taken out, then the fold, then the drop and one
rebuild), `wviewer::undrawn`, `wviewer::undrawn_say`. It speaks only when the press took a row
out or changed what has no curve.

### Rows, and how each was seen red

(The first cut's rows; the rows the two later passes added or rewrote, and their reds, are in
`## Repair pass` and `## Last pass`.) Each suite was run from this copy against the Tcl before, on both arms:
`XSCHEM_SHAREDIR=/home/analog/gbs15/R10/V/pre_src nice -n 15 ionice -c 3 env -u DISPLAY
AUDIT_DISPLAY=private tests/headless/run_suites.sh [--nogui] <suite>` (the launcher `rs.sh <tag>
d|n b <suite>...`; records `logs/red_d_b.txt`, `logs/red_n_b.txt`, taken before the rows for the
tabs and the two windows were added).

| suite | red on the code before | green on the code before (guards of what must not change) |
|---|---|---|
| `test_wave_sharedx_user_strip_2082` | display 9 FAILED (13 passed), no display 4 FAILED (5 passed): V2082-1 (3: the plain strips took `-9 -8`), V2082-2 (the toggle), V2082-3 (the card: `{v(b) 1 {-9 -8} -}`, the new strip too), V2082-4 `u`, V2082-6 (2) | a strip the user set too takes the window; a first strip nobody set hands it on; Shared X off; a range typed under Shared X moves every strip; the user's strip last; nobody's kind |
| `test_wave_typed_x_kept_2083` | display 5 FAILED (9 passed), no display 1 FAILED (2 passed): V2083-1 (the user's strip blanked), V2083-2 (the card: `{v(b) 1 {-9.602 -8} user}`, stored `{} {}`), V2083-3 (2) | a viewer door blanks neither; the same analysis hands the views back; an empty strip of the user's; a plain strip's typed X is dropped and does not come back |
| `test_wave_y_zoom_at_follow_2084` | display 6 FAILED (10 passed), no display 3 FAILED (1 passed): V2084-1 (3), V2084-2 (the card, and Ctrl-R once more), V2084-5 (a stored window) | the same analysis keeps the zoom; a typed Y stays; the user's own strip is left alone |
| `test_wave_undo_follows_view_2085` | display 14 FAILED (7 passed), no display 6 FAILED (0 passed): V2085-1 (no such proc), V2085-2 (the card: `{ok 1 {{-9.602 -8}}}` at both `u`, the walk), V2085-3 (2) | the fixture rows; the same analysis walks as before |
| `test_wave_undo_row_rule_2086` | display 5 FAILED (10 passed), no display 2 FAILED (0 passed): V2086-1 (no such proc), V2086-2 (the card: `acv` in the legend, no line), V2086-3 (six presses showed `v(lp)` drawn from the transient) | the reload itself; the cells; the cure followed; a viewer whose rows are of the analysis in view |

The rows added after that record (V2085-1 for the tabs' records, V2085-4 two tabs and two
windows) have their red in `logs/m4_b.txt` against `logs/m4_a.txt`: before, `tab 1: u` shows
three strips `1 {-9.602 -8}`; now `0 {0 1e-08}`.

### Rows of other suites that stated what the change alters (five, each with its old and new claim in a comment above it)

| row | old claim | new claim | why it is the user's rule and no weakening |
|---|---|---|---|
| MX11 of `test_wave_axes_dialog_1927` | Shared X switched on while the logarithmic first strip is zoomed: "the linear strip below takes that window, 100 to 1e4" | the linear strip below, whose kind nobody set, is NOT handed the window (`1 .. 1e6`); a second check keeps the unit rule the row was written for, the other way round (a linear first strip nobody set, the user's logarithmic strip below takes its window as the powers `2 .. 4`) | 2082's answer, word for word: the first strip's Log X in that fixture is the user's (the dialog's tick over a result that is no AC result). The suite has one check more |
| MS8 of `test_wave_made_strip_x_2027` | at an AC run the user's strip "shows the sweep too", `{v(b) 1 {0 6} user}` | it keeps its typed range, `{v(b) 1 {-9 -8} user}` | 2083's answer ("over another analysis it shows nothing until the range is changed, as now"); what the row guards (the user's strip hands no window on) still holds |
| FO1 of `test_wave_axis_undo_and_follow_1971` | a strip that follows at a run's plot: "its Y stays", `0 3` | a Y window it stored and nobody typed is given up (`{} {}`); a Y the user typed stays (`0 3`, a third value in the same check) | 2084's answer at the rule every door of the follow shares; the typed case is now stated where it was not |
| FV6 of `test_wave_follow_at_reload_1987` | the first `u` after a Ctrl-R onto AC shows "the kind of that edit's time, linear, over the AC result" | the kind of the result in view, logarithmic, the whole sweep | 2085's answer ("That changes the first `u`, which is older") |
| FV14 of `test_wave_follow_at_reload_1987` | after a visit of an AC result and the way back, `u` "shows the typed range again" (a range typed on a plain strip) | `u` leaves the strip on the whole transient | it follows from 2085 as built (the step followed the AC result); listed under "Decisions that are the user's", 5 |

**`test_wave_axis_undo_and_follow_1971` and the two `u`** (the brief's question): no row of that
suite moves for issue 2085 as built. FO1 moves for issue 2084.

**`test_wave_grid`**: no row turned. One name added to the list `gx_must` (`step_rows`, with its
comment): the new rebuild in `wviewer::step_rows` folds the strips first, and rows GX1 (the
order) and GX4 (every `wviewer::regenerate $token` site is in a list) hold it.

### What was run on the first cut, with the verdict lines (the repair pass's runs are in `## Repair pass`)

Everything through `tests/headless/run_suites.sh`, `nice -n 15 ionice -c 3 env -u DISPLAY
AUDIT_DISPLAY=private` (the display arm at `AUDIT_SCREEN=1920x1080x24`), ONE suite at a time
with the load read before each (`rs.sh`; above 14 it sleeps 60 seconds), after the last change
of `src/wave_viewer.tcl` (`fam.sh`; records `logs/last_d.txt`, `logs/last_n.txt`,
`logs/last_l.txt`):

- **My five suites, display arm**: `test_wave_sharedx_user_strip_2082` ALL PASS (22 checks),
  `test_wave_typed_x_kept_2083` (14), `test_wave_y_zoom_at_follow_2084` (16),
  `test_wave_undo_follows_view_2085` (28), `test_wave_undo_row_rule_2086` (16).
  **No display**: (9), (3), (4), (9), (3), each with its one `skip:` line that names the rows
  which need a display.
- **`test_wave_grid`**: display ALL PASS (770 checks), no display ALL PASS (516 checks).
- **The family, display arm, 28 suites, 28 passed**: `test_wave_axis_undo_and_follow_1971` (68),
  `test_wave_follow_at_reload_1987` (36), `test_wave_made_strip_x_2027` (22),
  `test_reload_row_with_no_curve_2021` (63), `test_wave_empty_strip_and_undo_1945` (70),
  `test_wave_fit_zoom_undo_1922` (161), `test_wave_noise_log_x_2024` (26),
  `test_wave_add_graph_undo` (32), `test_wave_axis_menu` (69), `test_wave_grid` (770),
  `test_wave_axes_dialog_1927` (221), `test_wave_undo_view_1781` (50),
  `test_wave_split_keeps_axis_kind_1942` (79), `test_wave_subwindows` (610), `test_wave_tabs`
  (174), `test_ase_replace_keeps_1765` (274), `test_wave_axis_zoom` (371),
  `test_wave_zoom_steps_1917` (125), `test_wave_wheel_axis_1910` (137), `test_wave_ac_axes` (67),
  `test_phase_own_strip_2022` (45), `test_phase_rows_plot_1986` (189), `test_results_select`
  (378), `test_wave_overlay_latest_1780` (801), `test_wave_modes` (489), `test_wave_clear_all`
  (76), `test_wave_expr_reattach_1734` (76), `test_ase_saved_results_1705` (92).
- **The family and the fences, no display, 35 suites**: the same 28 passed ((30), (5), (9), (19),
  (29), (40), (11), (22), (29), (516), (77), (8), (26), (302), (56), (78), (200), (19), (18),
  (54), (24), (189), (378), (167), (212), (3), (35), (79) checks in that order), and
  `test_issue_stamp` (102), `test_home_isolation` (123), `test_registered_banner_1626` (10),
  `test_ase_simchoice_1395` (31), `test_fluid_capture_1817`, `test_no_untitled_litter` (21)
  passed. **One red in that run, mine, repaired**: `test_startup_quiz` row A15 (the proof of my
  entry `wv-u-after-ctrl-r-keeps-the-axis-of-the-result` named `wviewer::hist_follow` as the
  caller of `wviewer::step_follow`; since the tabs' records it is `wviewer::stack_follow`). The
  proof was corrected in the bank and three suites run again (`logs/quiz_n.txt`):
  `test_startup_quiz` ALL PASS (506 checks), `test_issue_stamp` (102),
  `test_registered_banner_1626` (10). That one proof is the only change of a source file after
  the family started.
- **`--logdir`** (rows that read what the Command window was told):
  `test_wave_undo_row_rule_2086` ALL PASS (16), `test_wave_undo_follows_view_2085` (28),
  `test_reload_row_with_no_curve_2021` (63).
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10v`: `terminators: 2 (want 2)`,
  `hcases: 344 entries, last=headless/test_no_untitled_litter, dups=0`, `dcases: 286 entries,
  last=headless/test_no_untitled_litter, dups=0`, the quiz bank complete with no id twice.
  `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)` (in a linked worktree).
- Two family runs of mine were stopped by me (my own process group) when the source changed
  under them; their partial records are `logs/fam_d_a.txt` (the first cut of 2085: it showed the
  thirteen reds named above) and the first `logs/last_d.txt`, overwritten by the last run.
- The full regression was not run (the driver's). Eight copies of a suite side by side
  (COMMON.md, point 55) were NOT started: point 57 of the same file forbids it since.
- **Waits on load**: six waits of 60 seconds in `rs.sh` (`logs/waited.txt`), 6 minutes in all;
  no start was made above 14.

### Quiz

Five entries, one per thing a designer will notice: `wv-sharedx-your-first-strip-keeps-its-range`
(false) and `wv-typed-x-on-your-strip-kept-at-a-run` (true) under `Waveform viewer X axis` (now
4 of 6); `wv-ctrl-r-other-analysis-gives-up-the-y-zoom` (false),
`wv-u-after-ctrl-r-keeps-the-axis-of-the-result` (true) and
`wv-u-does-not-draw-a-row-of-another-analysis` (false) under the new topic `Waveform viewer
reload` (3 of 6). `Waveform viewer undo` has one place left and is the neighbour S's ground. No
existing entry is made wrong (row A15 over the whole bank is green).

### Files changed (`git status --short`)

```
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/headless/test_wave_axes_dialog_1927.tcl
 M tests/headless/test_wave_axis_undo_and_follow_1971.tcl
 M tests/headless/test_wave_follow_at_reload_1987.tcl
 M tests/headless/test_wave_grid.tcl
 M tests/headless/test_wave_made_strip_x_2027.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2082-waveform-viewer-shared-x-a-first-strip-whose-kind-the-user-set-hands-its-window-to-no-plain-strip.md
?? doc/claude/issues/2083-waveform-viewer-the-x-range-typed-on-the-users-own-strip-is-kept-at-a-runs-plot.md
?? doc/claude/issues/2084-waveform-viewer-the-y-window-of-a-zoom-is-given-up-at-a-ctrl-r-onto-another-analysis.md
?? doc/claude/issues/2085-waveform-viewer-no-u-leaves-the-result-in-view-on-the-x-kind-of-another-analysis.md
?? doc/claude/issues/2086-waveform-viewer-after-u-the-rule-of-the-reload-holds-for-a-row-of-another-analysis.md
?? doc/claude/left_1915_batch/receipts/R10-V-fix.md
?? tests/headless/test_wave_sharedx_user_strip_2082.tcl
?? tests/headless/test_wave_typed_x_kept_2083.tcl
?? tests/headless/test_wave_undo_follows_view_2085.tcl
?? tests/headless/test_wave_undo_row_rule_2086.tcl
?? tests/headless/test_wave_y_zoom_at_follow_2084.tcl
?? tests/headless/wave_xy_lib.tcl
```

(The list after the last pass, the first cut's again. `doc/claude/left_1915_batch/CREW_BRIEF.md`
was untracked in the copy before I started and is not mine.) `tests/headless/wave_xy_lib.tcl` is the fixture four of the suites share (the helper
procs of `test_wave_made_strip_x_2027.tcl` under their names there, with a real right-button
box, real keys, Shared X and the status line's word added); it starts nothing itself.
`NUMBERING.md` is not touched. The probe folder keeps `pre_src` (links and one file, 1.6 MB)
and `reh/` (1.9 MB; every throwaway HOME and scratch workarea was removed at its run's end).

### The states beside the cards that were tried

- **Two tabs** (`m4.tcl`, row V2085-4): a box on the AC plot of tab 1, a second tab made, Ctrl-R
  onto the transient with tab 2 shown; back in tab 1 `u` leaves the strips linear over the whole
  run (before: logarithmic). The steps of a tab that is not shown are in its record, and
  `wviewer::hist_follow` rewrites them there; nothing of this item lives in a variable a tab
  switch swaps (the marks are keys of the strips, the steps are the lists the tabs already
  keep).
- **Two windows** (two sessions, row V2085-4): a Ctrl-R onto the transient in the first leaves
  the second, still over its AC result, as it was: its `u` shows the whole sweep, its `U` the
  box again.
- **A state as it was saved before the change** (`m4.tcl`, O3: a strip with Log X and a stored
  X over a transient and no mark of the user's): it draws as before; `Linear X` chosen on it and
  `u` gives the Log X and the range back; Shared X switched on hands the first strip's window on
  as before (no strip carries the mark). A saved state holds no new key: this item stores
  nothing new in a strip.
- **The action log** (`m4.tcl`, L4): a typed X, a box, Ctrl-R, `u`, `u`, `U` write
  `wviewer::axes_apply ...`, `wviewer::zoom_to ...`, `wviewer::reload ...`, `wviewer::undo ...`
  (twice), `wviewer::redo ...`: the lines they wrote before; a replay runs the same procs, so
  the steps follow at the replayed reload and the reload's rule is asked at the replayed `u`.
  `test_wave_undo_row_rule_2086`, `test_wave_undo_follows_view_2085` and
  `test_reload_row_with_no_curve_2021` were run once with `--logdir`.
- **Shared X on before the kind is chosen** (`m1.tcl`, C82): the axis menu's Log X then sets
  every strip of the subwindow, every strip is the user's own, and all keep the typed range over
  the AC result, before and now (issue 2082, Limits).
- **The user's strip last** (B82, row V2082-5): as before. **The way back** to the analysis the
  range was typed over (row V2082-6). **Shared X off and on**. **`u` and `U`** across a range
  typed under Shared X (row V2082-4).
- **A run of another analysis in between** (2083, row V2083-3), **an empty strip of the user's**
  and **a strip nobody set** (row V2083-4).
- **The same analysis** at Ctrl-R (row V2084-3) and at `u` and `U` (row V2085-3); **a typed Y**
  (row V2084-4); **a kind the user set** in a step (row V2085-3).
- **No display**: none of the new code asks a window (`winfo`, `wm`, `focus`); the pure rows run
  on the arm without one.
- **Not tried**: a second ASE-L session window on the same bench; a campaign or `Re-run Point`
  under way (neither plots into the viewer); a read-only run directory; a noise result as the
  other analysis in the roads of 2084 and 2085; `xschem undo`/`xschem redo` of the SHEET (this
  item touches the viewer's own `u` and `U` only: no undo list of a sheet moves).

### In the user's form on the first cut (1366x768, a copy of the user's settings, the simulator copy; the pass's runs as typed are in `## Cards`)

The ninth round's rehearsal found three of these cards on its own roads; its launcher and its
two scripts were copied into `/home/analog/gbs15/R10/V/reh/` and run against this copy
(`reh/start.sh`: the user's start line on a scratch copy of `sky130A` inside a throwaway HOME,
`test_ac`, Tools > `Launch ASE-L`, Session > `Load State`, `ngspice_state1`; the simulator is
`/home/analog/gbs15/R9/simbin/ngspice`, `set num_threads=2`; `Status: Ready` after every run):

- `reh/logs/cw_1366.txt` (the zoom road: 2084 and 2085): after Ctrl-R onto `tranres` the top
  strip reads `X 0 .. 1e-07`, `Y 0.9 .. 0.92` (the ninth round's record:
  `Y 25.2 .. 80.27`); the first `u`: both strips `X 0 .. 1e-07 logx=0`, the viewer's line
  `Plot: single    press u again: that step, no change` (was `X -12 .. -7 logx=1`); the second
  `u`: one strip `out`, `minus`, `X 0 .. 1e-07 logx=0`.
- `reh/logs/c0_1366.txt` (the typed range: 2083): after the last Simulation > `Netlist and Run`
  the strip of `v(out)` reads `X -9 .. -8 logx=1 by=user` (was `X -12 .. -7`).
- `reh/logs/v82_1366.txt` against `reh/logs/v82b_1366.txt` (2082, a new script
  `reh/sc/v82.tcl`; `v82b` is the same road with the Tcl before,
  `XSCHEM_SHAREDIR=/home/analog/gbs15/R10/V/pre_src`): after Ctrl-R onto the saved AC result
  the second strip reads `X 0 .. 12 logx=1` with its curve and a trace on a new strip
  `X 0 .. 12` (before: both `X -9 .. -8`, empty); the user's first strip `X -9 .. -8` on both;
  `1k`, `100k` typed on the second strip under Shared X: all three `X 3 .. 5`; `u`: back. So
  this card's "Today" is now measured in the user's form too. With Shared X switched on over
  the transient the second strip reads `X 0 .. 1e-07` (before: `1e-09 .. 1e-08`, the first
  strip's window): decision 1.
- 2086 was driven on the suite's fixture with the real viewer and the real session window, not
  on the user's bench (its saved state holds no row written for one analysis).

## Join with S, F and P

`src/wave_viewer.tcl`, every proc of mine as it stands after the last pass, and what a join
must keep:

| proc | mine | must keep |
|---|---|---|
| `wviewer::shared_graphs` | one condition and a header paragraph | `set u0 [expr {[wviewer::dget $g0 xkindby {}] eq {user}}]` and `if {$u0 && [wviewer::dget $gg xkindby {}] ne {user}} { continue }` inside the loop over the strips |
| `wviewer::sharedx_keep` | one condition | the `continue` for a strip nobody set under a first strip the user set, before the `if {$now}` branch |
| `wviewer::sw_stored_apply` | one condition | `&& ([wviewer::dget $G xkindby {}] ne {user} \|\| [llength [wviewer::owned_indices $G]])` on the `drop` arm |
| `wviewer::strips_follow` | one condition in the loop that looks for a window; the last lines of the loop | `[wviewer::dget $C xkindby {}] ne {user}` (no window FROM a strip the user set); the stored Y blanked unless `wviewer::ytyped_is`; the answer's shape `{strips changed}` |
| `wviewer::run_follow` | two lines before the tabs' block; the `drop` block | the note `set followst($token) $st` (the second arm of `wviewer::follow_moved` reads it); `dict set drop $i y` for EVERY strip that follows |
| `wviewer::follow_moved` | the block inside the borrowed context | `wviewer::hist_follow` when `wviewer::follow_due`; the second arm for nothing shown (it reads and sets `followst`); both BEFORE `wviewer::run_follow` |
| `wviewer::forget` | one word | `followst` among the notes that go with the window |
| `wviewer::history_step` | `sr_was` before `wviewer::state_apply`, `wviewer::step_rows $token $sr_was` after the log line | both; nothing else of the proc is mine |
| `wviewer::step_follow`, `wviewer::stack_follow`, `wviewer::hist_follow`, `wviewer::step_rows` | new, placed after `wviewer::xkind_user_strips` | whole |

- **S and V meet in `wviewer::history_step`** (S is COMMITTED in `/home/analog/g10s` as
  `50eae8d5a`; read with `git -C /home/analog/g10s show 50eae8d5a -- src/wave_viewer.tcl`, not
  built, nothing run there). S puts an `if {$sn_plot} { comment } else { live line }` in the
  place of the ONE line `wviewer::log_action [list wviewer::$dir $token]`, which stands between
  my two statements. THE MERGED ORDER, from the line that names the step:

  ```
  set sn_kind [expr {$sn_plot ? {run} : {step}}]
  set sr_was {}                                          ;# V, issue 2086
  catch {set sr_was [wviewer::undrawn $token]}           ;# V
  wviewer::state_apply $token $snap $view
  if {$sn_plot} {                                        ;# S, issue 2072
    wviewer::log_action "# wviewer::$dir $token: a plot of ASE-L's rows is ..."
  } else {
    wviewer::log_action [list wviewer::$dir $token]
  }
  catch {wviewer::step_rows $token $sr_was}              ;# V, OUTSIDE both branches
  ```

  `sn_plot` is computed before all of it, as it was (a step whose fourth word is `replace` or
  `plot`), and the word `plot` goes on the step pushed to the other list (unchanged in both
  items).
- **S's marks on a step, as committed**: `replace` (`wviewer::replace_step_mark`: the step of
  `wviewer::owned_clear`, and S's Append step when the plot put another analysis' data in
  view), `replace-live` (the same step when the plot was typed in the Command window,
  `wviewer::typed_live`: its `u` is a live line of the log), `plot` (`wviewer::plot_step_mark`:
  an Append that kept the data in view; no mark at all when typed live).
  `wviewer::replace_step_kind` reads `[lindex $snap 3] ni {replace replace-live}` in S's commit
  (one word changed). That proc was mine in the ninth round; this round I did NOT change it, so
  S's line is the one to keep.
- **My rules on S's steps**: `wviewer::stack_follow` rewrites a step of any mark at a LATER load
  onto another analysis like any other step and keeps the fourth word, whichever it is
  (`wviewer::step_follow` replaces elements 0 and 2 only; a blank third element is left; row
  V2085-1 states it for a step marked `replace`); a run's plot never calls
  `wviewer::hist_follow`; `wviewer::step_rows` runs after `u` and `U` of every step, after S's
  log line. S's `was2072` is read before the plot's load; my `followst` is another note (the
  analysis of the follow before), set by `wviewer::run_follow`, which S's plot calls at its
  end as every plot does.
- **S's other hunks** of `src/wave_viewer.tcl` (`wviewer::auto_plot_strips` and the procs around
  it, `wviewer::apart_site`, `wviewer::add_trace`, `wviewer::plot_step_mark`, five new procs)
  are no proc of mine. S's stored X on a logarithmic strip made for a second file
  (`wviewer::made_strip_own_x`) is on a strip whose traces name their file, so
  `wviewer::strips_follow` leaves it on its data's kind; its kind is not the user's, so
  Shared X hands its window on as before.
- **F**: `wviewer::trace_yunit` (one line) and `wviewer::validate_rpn` (one token; its
  arguments are kept). `wviewer::undrawn`, which `wviewer::step_rows` calls, asks
  `wviewer::validate_rpn`. No hunk meets.
- **P** (it owns `wviewer::undrawn_say`, `wviewer::reload` and the words): `wviewer::step_rows`
  CALLS `::ase::ui::reload_refuse $token $type 0`, `::ase::ui::reload_refuse $token $type`,
  `wviewer::undrawn $token` and `wviewer::undrawn_say $token $dead $rf $type`, as
  `wviewer::reload` does, and writes no words. If P gives one of them another argument list or
  folds the three into one helper for the other doors, `wviewer::step_rows` must call that.
- **`tests/headless/test_wave_grid.tcl`**: mine is ONE name in the list `gx_must`, `step_rows`,
  and its comment above the list. S turned another list (row GZP33's). A join keeps both.
- **`tests/run_regression.tcl`**: five lines in each list before `test_no_untitled_litter`.
  **`src/startup_quiz_bank.tcl`**: five entries before the comment `# issue 2022: a phase stands
  apart in single-plot mode.`; topics `Waveform viewer X axis` (4 of 6 with mine) and the new
  `Waveform viewer reload` (3 of 6).
- **JOIN ROWS, to be added on the merged tree (none can run before the merge).** The reader's
  five (`verify10_V.md`, "For the join"):
  (J1) a step marked `plot` and one marked `replace` that hold a row of another analysis: `u`
  takes the row out and says it once.
  (J2) S's Append plot with the same data in view, a Ctrl-R onto another analysis, `u`: the
  strips on the kind in view, the appended rows off, S's comment in the log, the mark still on
  the step.
  (J3) S's row S2072-8 with a row written for the first analysis on screen: what `u` shows and
  says, `U` back.
  (J4) V2086-1's text check after the merge (the call after `wviewer::state_apply`, S's
  `if/else` between).
  (J5) the road of R1 (the user's kind on the run's own strip) under Append.
  And the five of S's reader (`verify10_S2.md`, C4):
  (K1) S2072-9 and S2072-10 as they are, with `wviewer::step_rows` in the path.
  (K2) a plot under Append that kept the data in view; Results > `Select…` of another analysis
  and Ctrl-R; `u`: the session log holds a COMMENT for that `u` (the word `plot` came through
  `wviewer::hist_follow`), and the strips are on the X kind of the data in view.
  (K3) S2072-11 with a row of another analysis on the sheet at the `u`: the log's new part
  holds the comment, no `wviewer::undo`, and no line of `wviewer::step_rows`' own.
  (K4) S2072-8 as it is (the mark `replace`, the strip logarithmic after `u`).
  (K5) the row for F.
  (J6) Shared X on, a first strip whose kind the user set with a window, a strip nobody set
  beside it; a load or a run of another analysis; `u` of a step marked `replace`, of one marked
  `replace-live`, of one marked `plot` and of an ordinary one: at no press does a strip nobody
  set hold the user's window (`wviewer::replace_step_kind` gives the user's strip back as the
  step holds it; `wviewer::shared_graphs` reads its kind).
  THE FIXTURES three of them need: J1 for a step marked `plot` needs a row of the first
  analysis put on the sheet by an EARLIER plot, then the plot under Append, then a Ctrl-R onto
  another analysis; J1 and K3 for a step marked `replace-live` need the plot typed in the
  Command window (`wviewer::typed_live`: its `u` is a live line of the log, and
  `wviewer::step_rows` runs after it as after any other); K5 is named "the row for F" by S's
  reader with no steps: it is item F's row for its AC rows on the merged tree, and its steps
  are F's to give.
- **The rows of mine that would catch a wrong join**: V2082-1 and V2082-2 (the two Shared X
  conditions, both arms), V2082-9 (`u` and `U` across a load); V2083-1 (the
  `drop` arm with and without ASE-L's own trace; no window from a strip the user set); V2084-1
  and V2084-2, V2084-6 (the screen's Y: only with a display); V2085-1 (both lists, the tabs'
  records, the two doors in `wviewer::follow_moved` before `wviewer::run_follow`, and that
  `wviewer::history_step` holds no step rule); V2086-1 (the call after `wviewer::state_apply`,
  and the three calls of the reload's rule by their text) and V2086-2; GX1 and GX4 of
  `test_wave_grid`; the proofs of the five quiz entries; and the five turned rows (MX11, MS8,
  FO1, FV6, FV14).

## Cards

Looks (what the user sees), confirm cards (a choice of mine each) and defect cards (older things
met and not built). EVERY CARD CARRIES ITS OWN START LINES AND ITS OWN STEP TO To leave: File > `Quit Xschem`, `No` at each question; in the second terminal `cd` and
  `rm -rf ~/r10try_wa`.; every
start line carries `--norecent`; nothing is written into the user's tree or `~/.xschem` except
the window's place (`~/.xschem/geometry`, as after any start); the simulations run in the
scratch workarea (`--netlist_path`; measured: without it they land in `~/.xschem/simulations`).
The first of the four lines makes the workarea ANEW (one left by another card makes the `ln -s`
fail, and an old `src` link is then used). Menu entries are named by label. KEYS: Ctrl-R, `u`,
`U` and `f` here are the WAVEFORMS window's own keys (its plot binds them; the user's settings
set no key set of their own for it): the pointer must be over the waveforms and that window
must hold the keyboard (click its title bar first).

**Run as typed, off screen** (item J's method, its launcher copied to `reh/typed.sh`): each
card's four terminal lines verbatim by a shell whose HOME is a throwaway copy of the user's
settings (the Tip of the day as they have it), at 1366x768 under openbox, xschem through the
tree's `gated_xschem.sh` on a private display, nothing added to the start line (the script that
presses the card's steps is sourced from the HOME's `~/.xschem/colors`); the simulator is the
copy `/home/analog/gbs15/R9/simbin/ngspice`. Every step pressed by its menu label, the keys
sent to the Waveforms window with the pointer over it, the right-button drag as a drag; the
step to leave included. ON THE LAST STATE (after the last pass): L3 (`reh/logs/p_L3.txt`), C1
part A and part B (`p_C1a.txt`, `p_C1b.txt`), C5 (`p_C5.txt`) and the closing reader's road of
its finding at `u` (`p_U3.txt`). ON THE REPAIR PASS'S STATE, in procs the last pass did not
touch: L1, L2, L4, C2, C3, C4, D2 (`p_L1.txt`, `p_L2.txt`, `p_L4.txt`, `p_C2.txt`, `p_C3.txt`,
`p_C4.txt`, `p_D2.txt`). After each run the launcher wrote what was left: xschem ended with
exit 0; the recent list absent before and after; of `~/.xschem` only `geometry` newer than the
start; the copy `~/r10try_wa/sky130A` equal to the tree's; `git status` of the tree's `sky130A`
empty, no autosave file, no `untitled` file.

- **L1 (2084 and 2085) the zoom, the saved transient and two `u`.** 
  In a second terminal: `cd` to the root of the tree with the change, then type the four lines
  `rm -rf ~/r10try_wa`
  `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
  `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
  `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
  If the Tip of the day comes up, press its `Close`. Tools > `Launch ASE-L`; in the ASE-L window
  Session > `Load State`, click `ngspice_state1`, `OK`.
  1. Simulation > `Netlist and Run`; when the status reads `Ready`, Results > `Save…`, type
  `tranres`, `OK`. 2. In the Analyses pane click the `Enable` box of the row `tran` (it
  unticks); press the plot button `~`: two strips over the AC result. 3. Drag with the RIGHT
  button inside the top strip, from its lower left third to its upper right. 4. Results >
  `Select…`, click the row `tranres`, `Select`, `Close`. 5. Pointer on the waveforms, Ctrl-R.
  SEE: both strips show the whole transient, `0` to `100n`, and the top strip shows its two
  curves near 0.9 V (before: an empty strip on the Y window of the zoom). 6. Press `u`. SEE: the
  transient still on a linear time axis (before: `1p` to `100n` in decades), and `press u
  again: that step, no change` in the line at the foot of the Waveforms window. Press `u`
  again: one strip, `out` and `minus`, still linear. 7. Results > `Delete…`, click `tranres`,
  `Delete`, `OK`, `Close`. To leave: File > `Quit Xschem`, `No` at each question; in the second terminal `cd` and
  `rm -rf ~/r10try_wa`.
- **L2 (2083) the range typed on your own strip.** 
  In a second terminal: `cd` to the root of the tree with the change, then type the four lines
  `rm -rf ~/r10try_wa`
  `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
  `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
  `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
  If the Tip of the day comes up, press its `Close`. Tools > `Launch ASE-L`; in the ASE-L window
  Session > `Load State`, click `ngspice_state1`, `OK`.
  1. Simulation > `Netlist and Run`: the transient. 2. In the Waveforms window Graph > `Add
  Graph`; Graph > `Add Trace...`, `v(out)` onto the new strip; right-click the X axis of that
  strip, `Log X`; Graph > `Axes...`, that strip, `1n` in `X min (blank=auto):` and `10n` in `X
  max (blank=auto):`, `OK`: the strip shows 1 ns to 10 ns. 3. In the Analyses pane click the
  `Enable` box of the row `tran` (it unticks), press `~`: the AC result; your strip shows
  nothing, as before. 4. Click that `Enable` box again (ticked), Simulation > `Netlist and
  Run`. SEE: your strip is back on 1 ns to 10 ns with `v(out)` in it (before: the whole run,
  `1p` to `100n`, and the range gone). To leave: File > `Quit Xschem`, `No` at each question; in the second terminal `cd` and
  `rm -rf ~/r10try_wa`.
- **L3 (2082) Shared X with your own strip first.** 
  In a second terminal: `cd` to the root of the tree with the change, then type the four lines
  `rm -rf ~/r10try_wa`
  `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
  `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
  `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
  If the Tip of the day comes up, press its `Close`. Tools > `Launch ASE-L`; in the ASE-L window
  Session > `Load State`, click `ngspice_state1`, `OK`.
  1. Analyses > `Choose…`, click `tran`, click `Enable` (it unticks), `OK`; Simulation >
  `Netlist and Run`; Results > `Save…`, type `acres10`, `OK`. 2. Analyses > `Choose…`, `tran`,
  `Enable` (ticked), `OK`; Simulation > `Netlist and Run`: the transient. Graph > `Add Graph`;
  Graph > `Add Trace...`, `v(out)` onto the new strip. 3. Right-click the X axis of the FIRST
  strip, `Log X`; Graph > `Axes...`, the first strip, `1n` and `10n`, `OK`. 4. Graph > `Shared
  X Axis`. 5. Results > `Select…`, click `acres10`, `Select`, `Close`; pointer on the waveforms,
  Ctrl-R. SEE: the second strip shows the AC sweep with its curve (before: empty, on your
  strip's range); your first strip keeps its range and shows nothing. 6. Graph > `Add Graph`;
  Graph > `Add Trace...`, `v(minus)` onto the new strip: SEE it on the sweep too. 7. Graph >
  `Axes...`, the second strip, `1k` and `100k`, `OK`: SEE all three strips on 1 kHz to 100 kHz.
  8. `u`: your strip on its own range again, the other two on the sweep. 9. Results >
  `Delete…`, click `acres10`, `Delete`, `OK`, `Close`. To leave: File > `Quit Xschem`, `No` at each question; in the second terminal `cd` and
  `rm -rf ~/r10try_wa`.
- **L4 (2086) `u` after a reload does not draw a row of another analysis.** 
  In a second terminal: `cd` to the root of the tree with the change, then type the four lines
  `rm -rf ~/r10try_wa`
  `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
  `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
  `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
  If the Tip of the day comes up, press its `Close`. Tools > `Launch ASE-L`; in the ASE-L window
  Session > `Load State`, click `ngspice_state1`, `OK`.
  1. Simulation > `Netlist and Run`; Results > `Save…`, type `tranres`, `OK`. 2. In the
  Analyses pane click the `Enable` box of the row `tran` (it unticks). Press the button `-->`
  at the right of the ASE-L window: the form `Add Output`; type `vf(out)` in `Expression:`,
  click `Plot`, `OK`. 3. Press the plot button `~`: the top strip shows `out`, `minus` and
  `v(out)`; the Value cell of the row `vf(out)` reads `wave`. 4. Graph > `Axes...`, the first
  strip, `1k` in `X min (blank=auto):` and `100k` in `X max (blank=auto):`, `OK` (one edit to
  take back). 5. Results > `Select…`, click `tranres`, `Select`, `Close`; pointer on the
  waveforms, Ctrl-R. SEE: both strips show the transient; `v(out)` is gone from the top strip;
  the Value cells of `vf(out)` and `phout` read `no curve`; the Command window (it may lie
  under the other windows: bring it up) says a line for each. 6. Press `u`. SEE: `v(out)` does
  NOT come back on the top strip (before: it was drawn from the transient under that name); the
  Command window says `ase: no curve after the reload for 'vf(out)': Cannot plot vf(): the
  waveform viewer shows transient; select a result that holds an AC analysis in Results > Select
  and press ~ to plot the AC rows`, and the line of `phout` once more; both cells still read `no
  curve`. 7. Press `u` again: one strip, `out` and `minus`. 8. Results > `Delete…`, click `tranres`, `Delete`, `OK`, `Close`. To leave: File > `Quit Xschem`, `No` at each question; in the second terminal `cd` and
  `rm -rf ~/r10try_wa`.

Confirm cards (each a choice of mine; the issue files' Open lists hold them):

- **C1 (2082): under Shared X the strips nobody set are not given the window of a first strip
  whose kind you set, ON A FRESH WINDOW TOO, and in a state saved before.** Two parts, each
  with its own start.
  PART A. 
  In a second terminal: `cd` to the root of the tree with the change, then type the four lines
  `rm -rf ~/r10try_wa`
  `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
  `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
  `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
  If the Tip of the day comes up, press its `Close`. Tools > `Launch ASE-L`; in the ASE-L window
  Session > `Load State`, click `ngspice_state1`, `OK`.
  1. Simulation > `Netlist and Run`: the transient. 2. Graph > `Add Graph`; Graph > `Add
  Trace...`, `v(out)` onto the new strip. 3. Right-click the X axis of the FIRST strip, `Log
  X`; Graph > `Axes...`, the first strip, `1n` and `10n`, `OK`. 4. Graph > `Shared X Axis`.
  SEE: your first strip shows 1 ns to 10 ns; the second strip stays on the whole run, `0` to
  `100n` (before this round it took 1 ns to 10 ns). 5. Graph > `Axes...`, the second strip,
  `2n` and `5n`, `OK`. SEE: both strips on 2 ns to 5 ns (a range typed under Shared X is every
  strip's). To leave: File > `Quit Xschem`, `No` at each question; in the second terminal `cd` and
  `rm -rf ~/r10try_wa`.
  PART B. 
  In a second terminal: `cd` to the root of the tree with the change, then type the four lines
  `rm -rf ~/r10try_wa`
  `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
  `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
  `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
  If the Tip of the day comes up, press its `Close`. Tools > `Launch ASE-L`; in the ASE-L window
  Session > `Load State`, click `ngspice_state1`, `OK`.
  1. In the Analyses pane click the `Enable` box of the row `tran` (it unticks); Simulation >
  `Netlist and Run`: two strips over the AC result. 2. Right-click the X axis of the FIRST
  strip, `Linear X`; Graph > `Axes...`, the first strip, `100` and `10k`, `OK`. 3. Graph >
  `Shared X Axis`. SEE: your first strip shows 100 Hz to 10 kHz on a linear axis; the second
  strip stays on the whole sweep (before this round it took 100 Hz to 10 kHz). To leave: File > `Quit Xschem`, `No` at each question; in the second terminal `cd` and
  `rm -rf ~/r10try_wa`.
  A STATE SAVED BEFORE this change with such a first strip under Shared X draws as part A's
  step 4 when it is loaded now: no steps for a hand (it needs a state saved by the build of
  before); held by row V2082-7 (a viewer state made and read back) and measured by the
  reader's probes (`Vv/p6.tcl`, `Vv/p13.tcl`).
  THE OTHER OPTION, the narrow rule: only a window left from another analysis is withheld, so
  parts A and B share your range as before the round and a saved state draws as it did. It
  was built in the repair pass and taken out again: it needs a mark on the strip, the same
  mark on every step of the undo history and in saved states, and the analysis in the mark;
  as built (the mark on the strips on screen) `u` after card L3's own road put every strip on
  the stale window, and the way back did not share the range again.
- **C2 (2083): your own strip keeps its range at a run of ANOTHER analysis and shows nothing
  there.** 
  In a second terminal: `cd` to the root of the tree with the change, then type the four lines
  `rm -rf ~/r10try_wa`
  `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
  `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
  `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
  If the Tip of the day comes up, press its `Close`. Tools > `Launch ASE-L`; in the ASE-L window
  Session > `Load State`, click `ngspice_state1`, `OK`.
  1. Simulation > `Netlist and Run`. 2. Graph > `Add Graph`; Graph > `Add Trace...`, `v(out)`
  onto the new strip; right-click its X axis, `Log X`; Graph > `Axes...`, that strip, `1n` and
  `10n`, `OK`. 3. Analyses > `Choose…`, click `tran`, click `Enable` (it unticks), `OK`;
  Simulation > `Netlist and Run`. SEE: the run's strips show the AC sweep; YOUR strip is empty,
  still on 1 ns to 10 ns (before: it showed the sweep, and your range was gone for the next
  transient); the Command window says `v(out) has no data in the window shown, press f in the
  viewer to fit.` 4. Pointer on the waveforms, `f`: your strip shows the sweep (and the typed
  range is given up). The other option: at a run of another analysis the range is given up as
  before, and kept only at a run of the analysis it was typed over. To leave: File > `Quit Xschem`, `No` at each question; in the second terminal `cd` and
  `rm -rf ~/r10try_wa`.
- **C3 (2084): a Y range you typed stays over the other analysis, also under a zoom.** 
  In a second terminal: `cd` to the root of the tree with the change, then type the four lines
  `rm -rf ~/r10try_wa`
  `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
  `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
  `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
  If the Tip of the day comes up, press its `Close`. Tools > `Launch ASE-L`; in the ASE-L window
  Session > `Load State`, click `ngspice_state1`, `OK`.
  1. Simulation > `Netlist and Run`; Results > `Save…`, type `tranres`, `OK`. 2. In the
  Analyses pane click the `Enable` box of the row `tran` (it unticks); press the plot button
  `~`. 3. Graph > `Axes...`, the first strip, `20` in `Y min (blank=auto):` and `90` in `Y max
  (blank=auto):`, `OK`. 4. Drag with the RIGHT button inside the top strip. 5. Results >
  `Select…`, click `tranres`, `Select`, `Close`; pointer on the waveforms, Ctrl-R. SEE: the top
  strip is on Y 20 to 90, the range you typed (not the zoom's), over the transient at 0.9 V:
  it shows no curve. 6. `f`: the curves, `Y 0.9 .. 0.92`. The other option: a typed Y is given
  up at such a Ctrl-R as a zoom's is. 7. Results > `Delete…`, click `tranres`, `Delete`, `OK`,
  `Close`. To leave: File > `Quit Xschem`, `No` at each question; in the second terminal `cd` and
  `rm -rf ~/r10try_wa`.
- **C4 (2085): a range typed over the transient does not come back by `u` after a visit of an
  AC result.** 
  In a second terminal: `cd` to the root of the tree with the change, then type the four lines
  `rm -rf ~/r10try_wa`
  `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
  `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
  `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
  If the Tip of the day comes up, press its `Close`. Tools > `Launch ASE-L`; in the ASE-L window
  Session > `Load State`, click `ngspice_state1`, `OK`.
  1. Analyses > `Choose…`, click `tran`, click `Enable` (it unticks), `OK`; Simulation >
  `Netlist and Run`; Results > `Save…`, type `acres10`, `OK`. 2. Analyses > `Choose…`, `tran`,
  `Enable` (ticked), `OK`; Simulation > `Netlist and Run`; Results > `Save…`, type `tranres`,
  `OK`. 3. Graph > `Axes...`, the first strip, `10n` and `50n`, `OK`; then Graph > `Add Graph`
  (a second edit). 4. Results > `Select…`, click `acres10`, `Select`, `Close`; Ctrl-R: the
  sweep. 5. Results > `Select…`, click `tranres`, `Select`, `Close`; Ctrl-R: the whole
  transient (the typed range is not back: the card you left). 6. `u` (it takes the added strip
  back). SEE: the strip still shows the whole transient, `0` to `100n` (before: `u` showed 10
  ns to 50 ns again). The other option: decide at each `u`, which brings that range back and
  takes back less faithfully a kind that carries no mark. 7. Results > `Delete…`, `acres10` and
  `tranres`, each `Delete`, `OK`; `Close`. To leave: File > `Quit Xschem`, `No` at each question; in the second terminal `cd` and
  `rm -rf ~/r10try_wa`.
- **C5 (2086): `U` asks the rule as `u` does, and a press that changes nothing about the rows
  says nothing.** 
  In a second terminal: `cd` to the root of the tree with the change, then type the four lines
  `rm -rf ~/r10try_wa`
  `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
  `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
  `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
  If the Tip of the day comes up, press its `Close`. Tools > `Launch ASE-L`; in the ASE-L window
  Session > `Load State`, click `ngspice_state1`, `OK`.
  1. Simulation > `Netlist and Run`; Results > `Save…`, type `tranres`, `OK`. 2. In the
  Analyses pane click the `Enable` box of the row `tran` (it unticks). Press the button `-->`
  at the right of the ASE-L window: the form `Add Output`; type `vf(out)` in `Expression:`,
  click `Plot`, `OK`. 3. Press the plot button `~`: the top strip shows `out`, `minus` and
  `v(out)`; the Value cell of the row `vf(out)` reads `wave`. 4. Graph > `Axes...`, the first
  strip, `1k` in `X min (blank=auto):` and `100k` in `X max (blank=auto):`, `OK` (one edit to
  take back). 5. Results > `Select…`, click `tranres`, `Select`, `Close`; pointer on the
  waveforms, Ctrl-R. SEE: both strips show the transient; `v(out)` is gone from the top strip;
  the Value cells of `vf(out)` and `phout` read `no curve`; the Command window (it may lie
  under the other windows: bring it up) says a line for each. 6. Press `u`. SEE: `v(out)` does
  NOT come back on the top strip (before: it was drawn from the transient under that name); the
  Command window says `ase: no curve after the reload for 'vf(out)': Cannot plot vf(): the
  waveform viewer shows transient; select a result that holds an AC analysis in Results > Select
  and press ~ to plot the AC rows`, and the line of `phout` once more; both cells still read `no
  curve`. 7. Press `u` again: one strip, `out` and `minus`. 8. Press `U`: SEE the two strips again, `v(out)` not drawn; the Command window says
  the line of `phout` once more. 9. Press `U` again: nothing is said, `v(out)` is not drawn.
  The other option: the rule at `u` alone. 10. Results > `Delete…`, click `tranres`, `Delete`,
  `OK`, `Close`. To leave: File > `Quit Xschem`, `No` at each question; in the second terminal `cd` and
  `rm -rf ~/r10try_wa`.

Defect cards (older, met, not built):

- **D1 (older; the log holds no line for Results > `Select…`): a replayed session does not end
  on the session's strips.** NO STEPS FOR A HAND: it was measured by the reader's probe
  (`/home/analog/gbs15/R10/Vv/p5.tcl`, the logs `Vv/alog_a`, `Vv/alog_b`), which builds the
  session and replays its log inside one start. A session with a typed X, a zoom, Results >
  `Select…` of the AC analysis, Ctrl-R, `u`, `u`, `U`, a typed X, `Select…` of the transient,
  Ctrl-R, `u`; its action log replayed (Tools > `Replay action log...`) on a viewer built the
  same way ends on other strips than the session did: the replayed Ctrl-R reads whatever is
  selected then. Before this round the two agreed on this road by chance.
- **D2 (older, both trees): a right-button zoom on a logarithmic strip gives the linear strip
  beside it the powers as its window.** 
  In a second terminal: `cd` to the root of the tree with the change, then type the four lines
  `rm -rf ~/r10try_wa`
  `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
  `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
  `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r10try_wa/sim`
  If the Tip of the day comes up, press its `Close`. Tools > `Launch ASE-L`; in the ASE-L window
  Session > `Load State`, click `ngspice_state1`, `OK`.
  1. Simulation > `Netlist and Run`. 2. Graph > `Add Graph`; Graph > `Add Trace...`, `v(out)`
  onto the new strip; right-click its X axis, `Log X`. 3. Drag with the RIGHT button inside
  that strip. SEE: the first strip (linear) reads a time axis from about -10.8 to -9.2 seconds
  and is empty (the logarithmic strip's window, about 17 ps to 0.65 ns, handed over as its
  powers of ten). Shared X Axis on or off. To leave: File > `Quit Xschem`, `No` at each question; in the second terminal `cd` and
  `rm -rf ~/r10try_wa`.
- **D3 (older)**: the word of a `u` that showed nothing (`press u again: that step, no change`)
  stands on the Waveforms window's line after a tab switch and after a Ctrl-R. No steps written.
- **D4 (older, named by the card of 2084)**: a cursor placed with `a` before a Ctrl-R onto
  another analysis keeps its number and is out of view. No steps written.
- **D5 (older, P's words)**: the reload's line says "after the reload" at a `u`, and is read
  only in the Command window, which the user's saved window places put under the others at
  1366x768. Seen in card L4's step 6.

## Decisions that are the user's

1. **2082 holds on a fresh window too, and in a state saved before** (confirm card C1; row MX11
   is turned): under Shared X the strips nobody set are never handed the window of a first
   strip whose kind the user set. It is the chosen sentence word for word. The narrow rule
   (only a stale window) was built and taken out (C1's other option).
2. **2083 keeps the range of a strip made by hand at a run of ANOTHER analysis too** (confirm
   card C2; row MS8 is turned): the strip shows nothing there until the range is changed, and
   the Command window names `f`. The run's own strip is as before the round.
3. **2083 also keeps a window the user's hand-made strip got from a zoom**; the kind decides,
   not how the window was made.
4. **2084 at every door of the follow, a run's plot too** (row FO1 is turned), and **a typed Y
   stays**, also under a zoom (confirm card C3).
5. **2085: the steps follow AT THE LOAD** (not at each `u`), on both lists, in every tab, also
   with nothing shown. With it a range typed on a strip nobody set goes from the steps when
   they follow another analysis (confirm card C4; row FV14 is turned).
6. **2085 not across a run** (the card the user left stands; measured by the reader: line for
   line the same on both trees).
7. **2086: `U` asks the rule as `u` does**, and the rule speaks only at a press that takes a
   row out or changes what has no curve (confirm card C5).

## Gaps I know of

- Defect card D1 (the replay) has no steps for a hand; it is the reader's measurement by probe.
- Cards L1, L2, L4, C2, C3, C4 and D2 were run as typed on the repair pass's state and not
  again after the last pass, which touched none of the procs on their roads but the two Shared
  X conditions (no card of those has Shared X on).
- 1920x1080 in the user's form was not run by me (the suites run at 1920x1080).
- 2086's sentence is the reload's and says "after the reload" at a `u` (P's words).
- A step that holds traces kept on data which is dropped AFTER the load that made the steps
  follow comes back as it was taken (issue 2085, Limits): not driven.
- Two analyses of one X kind (AC and noise, a transient and a DC sweep): no strip follows, so
  2084 and 2085 change nothing there (the issues' Limits; the reader drove a DC sweep).
- The join rows (J1 to J6, K1 to K5) cannot run before the merge.
- The family is the suites the brief and the rulings name, the registered Shared X suites and
  the fences; not every `test_wave_*` suite.

## Findings

### F1 (LOW, older, not built): the status word of a `u` that showed nothing stands after a tab switch and after a Ctrl-R

`m4.tcl`, T1 (`logs/m4_a.txt`); the reader's `p2.tcl` T and `p1.tcl` A. The word is kept per
window (`wviewer::status_note`). Defect card D3; issue 2085, Limits.

### F2 (LOW, older, P's words and place): the reload's line at a `u` says "after the reload" and is read only in the Command window

`logs/m2_a.txt`, `u 1`; the reader's F9. One call, no words of mine. Defect card D5; issue
2086, Limits.

### F3 (LOW, older, named by the card of 2084): a cursor keeps its number across a Ctrl-R onto another analysis

`reh/logs/cw_1366.txt`: `cursor A=22838.5` (a frequency) over a time axis of 100 ns; the reader:
out of view, no wrong number shown. Defect card D4.

### F4 (LOW, both trees): a first strip of the user's that shows nothing over the other analysis is said nowhere at Ctrl-R

Issue 2082, Open 2. At a RUN the Command window names such a strip and `f` (card C2).

### F5 (LOW, older, both trees): a right-button zoom on a logarithmic strip hands the linear strips the powers as their window

The reader's F11; run as typed, `reh/logs/p_D2.txt`. Defect card D2. Not built.

### F6 (LOW, older cause): a replay of a session that holds a Results > `Select…` does not end on the session's strips

The reader's F5. Defect card D1; issue 2085, Limits. Not built.

## What the driver must decide

- **`followst` stays** in `wviewer::run_follow`, `wviewer::follow_moved` and `wviewer::forget`:
  the ruling's list of what to take out names `forget`, but the note is R2's (a reload of the
  same analysis with nothing shown must rewrite no step). If it is to go, R2's second arm
  loses that guard.
- **Five rows of four older suites are turned** (MX11, MS8, FO1, FV6, FV14), each with its old
  and new claim; MX11 and the confirm card C1 are the price of 2082's rule on a fresh window.
- **2086's line says "after the reload" at a `u`**, at every `u` that brings the row back, and
  is read only in the Command window: P's words and place.
- **The join rows** (J1 to J6, K1 to K5) wait for the merged tree.

## Repair pass

(Read with `## Last pass`: of this pass R1, R2, R4, R5 and R6 stand as written here; R3's
narrow rule, the mark `xstale` and all that carried it, was taken out again in the last pass,
and row MX11 is turned again. The join section and the cards of this receipt are the last
pass's.)

9 December 2026, 03:01 to about 03:28 and, after the session was interrupted, 07:40 to 07:49.
The rulings: `/home/analog/gbs15/R10/rulings10_V.md` (R1 to
R6); the second reader's report: `/home/analog/gbs15/driver/verify10_V.md`, its probes
`/home/analog/gbs15/R10/Vv/`. Nothing committed; `snap.sh V 2` taken. The first cut's Tcl is
kept as a share directory for the reds: `/home/analog/gbs15/R10/V/cut1_src` (links to `src/`
with `wave_viewer.tcl` and `startup_quiz_bank.tcl` of `snap_V1` in place).

**The pass was interrupted and resumed.** At the interruption every change of a source file
and of a suite was made (the newest is of 03:16), the reds were taken, the cards had run as
typed, and the suite run on the pass's last state was under way: its display arm had ended (34
suites, 34 passed) and its arm without a display stood at 35 of 41, all passed (those records
are kept in `logs/interrupted/`). After the resume: every changed Tcl file answers `info
complete`; the diff of `src/wave_viewer.tcl` against the first cut (`snap_V1`) was read line by
line and holds no half-written proc (R1 to R4 whole, as listed below); nothing of mine was
running and no throwaway HOME was left; item S's commit `50eae8d5a` was read for the join
section; and the WHOLE suite run was made again from its start (display, no display,
`--logdir`): the verdicts below are that run's. Card L1, whose first run had started 17
seconds before the last change of the source (three lines for the tabs), was run again as typed
after the resume (`reh/logs/p_L1.txt`); every other card's run started after that change.

**Procs changed in this pass** (`src/wave_viewer.tcl` only): `wviewer::strips_follow` (R1 a),
`wviewer::sw_stored_apply` (R1 b), `wviewer::follow_moved` (R2, R3), `wviewer::run_follow` (R3,
R4), `wviewer::shared_graphs`, `wviewer::sharedx_keep`, `wviewer::restore`, `wviewer::seen_of`,
`wviewer::forget` (R3). **Added**: `wviewer::xstale_mark`, `wviewer::xstale_is` (R3). The quiz
bank: three entries (the proof and the text of the 2082 entry; the 2083 entry's text and proof;
one clause of the 2084 entry). `tests/headless/test_wave_axes_dialog_1927.tcl` is the tree's
file again.

| ruling | built or stop rule | what was done | rows, red first on the first cut's Tcl |
|---|---|---|---|
| R1 (F1, HIGH) | BUILT | (a) `wviewer::strips_follow` takes no window from a strip whose kind the user set (one condition in the loop that looks for a window); (b) 2083's condition in `wviewer::sw_stored_apply` holds only for a strip that holds none of ASE-L's own traces (`wviewer::owned_indices`): a strip made by hand, or an empty one. The strip the run's plot fills is blanked as before the round. | V2083-1 (two new checks, both arms: the filled strip of the user's is blanked; a plain strip takes no window from a filled strip the user set, and still takes one from a filled strip nobody set) and V2083-5 (display: the reader's `p10.tcl` A and B, both directions, each run twice). Red on the first cut: `{v(a) 1 {-9 -8} user} {v(b) 1 {-9 -8} -}` after the AC run, and the mirror `100 .. 1e+04` |
| R2 (F2, MEDIUM) | BUILT, about eight lines | `wviewer::follow_moved` has a second arm: with no waveform shown and data in view, `wviewer::hist_follow` is asked too, unless the follow before this load was on the analysis now in view (the note `followst`, which R3 keeps anyway). A first try (the analysis of the data in view before the load standing for the waveforms) did not work: Results > `Select…` has switched the data by then. | V2085-1 (the door: two calls of `wviewer::hist_follow` in `wviewer::follow_moved`) and V2085-5 (display: the reader's `p7.tcl` A; and a reload of the same analysis with nothing shown rewrites no step). Red on the first cut: `u` gave `{1 1 1}` on `-9.602 .. -8` |
| R3 (F3, MEDIUM) | BUILT, NOT inside the stop rule's size: about 22 new lines and 7 changed, where the rule said about fifteen | "Stale" is told by a mark on the strip, `xstale`, the two ends it stores, made when another analysis comes into view (`wviewer::run_follow`: the analysis of the follow before is noted per window, `followst`; a load notes what the waveforms showed, `wviewer::follow_moved`; a state read back notes its analysis, `wviewer::restore`). Telling stale itself is 16 lines (the two pure procs, five lines of `wviewer::run_follow`, two of `wviewer::follow_moved`); the rest carries it to the tabs that are not shown (four lines), to a state read back (two), keeps the mark out of "this press showed nothing" (`wviewer::seen_of`) and drops the note with the window (`wviewer::forget`). If that is too much, the first cut's wider rule is `snap_V1`. | V2082-1 and V2082-2 rewritten for the mark (both arms), V2082-3's fixture check (a fresh window is shared), V2082-6's last check (a range typed since is shared), V2082-7 (the reader's O1 and O3, as made and in a state read back with `wviewer::snapshot` and `wviewer::restore`; then Ctrl-R from that state), V2082-8 (two tabs). Red on the first cut: the two pure groups (no such proc), V2082-3's fixture `{v(b) 0 {0 1e-08} -}`, V2082-7 (both). V2082-8 is green on the first cut (its wider rule held in a second tab too), so its red was taken on the pass's own Tcl less the ONE line that marks a tab's record (`/home/analog/gbs15/R10/V/notabs_src`, `logs/red2_d_notabs.txt`): 1 FAILED (33 passed), that row alone, the two strips on `-9 .. -8`. **MX11 went back**: the file is the tree's, green (220 checks) |
| R4 (F6, LOW) | BUILT, two lines (the `drop` block is shorter than it was) | `wviewer::run_follow`: every strip that follows takes no Y from the screen, whether or not it stores one; a typed Y it stores is then what it shows. | V2084-6 (display: the reader's `p1.tcl` B road: Y typed `0.1 .. 0.9`, a box over it, Ctrl-R onto the transient). Red on the first cut: the zoom's Y |
| R5 (papers, cards) | DONE | Issue 2086's Limits say the line at every `u` that brings the row back (F4) and where it is read (F9); issue 2085's Limits have the replay (F5), the word that stands (F10) and two analyses of one X kind (F7); issue 2083's Limits have F7, the run's own strip, the one-strip case, and the line a run says; issue 2082 is rewritten for the narrowed rule. Cards: S0v makes the workarea anew; L4 rewritten as the reader ran it, with an X range as its one edit (no empty strip after Ctrl-R); C1 to C5 with hand steps; two new defect cards (D1 the replay, D2 the zoom on a logarithmic strip). | every card but D1 run AS TYPED at 1366x768 on the pass's last state (section `## Cards`) |
| R6 (join) | DONE | `## Join with S, F and P` rewritten: the merged order in `wviewer::history_step`, S's two marks, the ten join rows (the reader's J1 to J5, S's reader's K1 to K5). S's change was not built. | - |

**The turned rows of the older suites**: MX11 (`test_wave_axes_dialog_1927`) WENT BACK. MS8
(`test_wave_made_strip_x_2027`) STAYS turned: old `{v(b) 1 {0 6} user}`, new
`{v(b) 1 {-9 -8} user}`; its user's strip is made by hand, which is 2083's road. FO1
(`test_wave_axis_undo_and_follow_1971`), FV6 and FV14 (`test_wave_follow_at_reload_1987`) STAY
turned, as the rulings leave them.

**How the reds were taken**: the suites of this copy against the first cut's Tcl,
`XSCHEM_SHAREDIR=/home/analog/gbs15/R10/V/cut1_src nice -n 15 ionice -c 3 env -u DISPLAY
AUDIT_DISPLAY=private tests/headless/run_suites.sh [--nogui] <suite>` (records
`logs/red2_d_c1.txt`, `logs/red2_n_c1.txt`): display `test_wave_sharedx_user_strip_2082` 5
FAILED (15 passed), `test_wave_typed_x_kept_2083` 4 FAILED (19 passed),
`test_wave_y_zoom_at_follow_2084` 1 FAILED (17 passed), `test_wave_undo_follows_view_2085` 2
FAILED (31 passed); without a display 2 FAILED (0 passed), 2 FAILED (3 passed), ALL PASS (4
checks: R4's row needs a display), 1 FAILED (9 passed). The reds are exactly the rows named in
the table (the 2082 record was taken before row V2082-8 was added; that row's red is in the
table's R3 line).

**In the user's form, as typed, 1366x768** (`reh/logs/p_R1.txt`, the reader's script
`Vv/reh/sc/R1.tcl` copied): after the AC run the run's own strip reads `X 0 .. 12 logx=1
by=user`, `Y 0.31 .. 110`, with its curves, `phout` and the plain strip `v(minus)` `X 0 .. 12`
(the first cut: `X -9 .. -8`, empty, both); after the transient run again both strips `X 0 ..
1e-07`. The cards: section `## Cards`.

**Suites on the pass's last state** (`fam2.sh`; one suite at a time through `rs.sh`, the load
read before each; records `logs/last2_d.txt`, `logs/last2_n.txt`, `logs/last2_l.txt`):

- **Display arm, 34 suites, 34 passed** (checks in brackets). My five: `test_wave_sharedx_user_strip_2082` (34), `test_wave_typed_x_kept_2083` (23), `test_wave_y_zoom_at_follow_2084` (18), `test_wave_undo_follows_view_2085` (33), `test_wave_undo_row_rule_2086` (16). The four turned suites: `test_wave_axes_dialog_1927` (220), `test_wave_made_strip_x_2027` (22), `test_wave_axis_undo_and_follow_1971` (68), `test_wave_follow_at_reload_1987` (36). The family: `test_wave_grid` (770), `test_reload_row_with_no_curve_2021` (63), `test_wave_empty_strip_and_undo_1945` (70), `test_wave_fit_zoom_undo_1922` (161), `test_wave_noise_log_x_2024` (26), `test_wave_add_graph_undo` (32), `test_wave_axis_menu` (69), `test_wave_undo_view_1781` (50), `test_wave_split_keeps_axis_kind_1942` (79), `test_wave_subwindows` (610), `test_wave_tabs` (174), `test_ase_replace_keeps_1765` (274), `test_wave_axis_zoom` (371), `test_wave_zoom_steps_1917` (125), `test_wave_wheel_axis_1910` (137), `test_wave_ac_axes` (67), `test_phase_own_strip_2022` (45), `test_phase_rows_plot_1986` (189), `test_results_select` (378), `test_wave_overlay_latest_1780` (801), `test_wave_modes` (489), `test_wave_clear_all` (76), `test_wave_expr_reattach_1734` (76), `test_ase_saved_results_1705` (92), `test_ase_persist` (172).
- **No display, 41 suites, 41 passed.** My five: `test_wave_sharedx_user_strip_2082` (14), `test_wave_typed_x_kept_2083` (5), `test_wave_y_zoom_at_follow_2084` (4), `test_wave_undo_follows_view_2085` (10), `test_wave_undo_row_rule_2086` (3). The four turned suites: `test_wave_axes_dialog_1927` (77), `test_wave_made_strip_x_2027` (9), `test_wave_axis_undo_and_follow_1971` (30), `test_wave_follow_at_reload_1987` (5). The family and the fences: `test_wave_grid` (516), `test_reload_row_with_no_curve_2021` (19), `test_wave_empty_strip_and_undo_1945` (29), `test_wave_fit_zoom_undo_1922` (40), `test_wave_noise_log_x_2024` (11), `test_wave_add_graph_undo` (22), `test_wave_axis_menu` (29), `test_wave_undo_view_1781` (8), `test_wave_split_keeps_axis_kind_1942` (26), `test_wave_subwindows` (302), `test_wave_tabs` (56), `test_ase_replace_keeps_1765` (78), `test_wave_axis_zoom` (200), `test_wave_zoom_steps_1917` (19), `test_wave_wheel_axis_1910` (18), `test_wave_ac_axes` (54), `test_phase_own_strip_2022` (24), `test_phase_rows_plot_1986` (189), `test_results_select` (378), `test_wave_overlay_latest_1780` (167), `test_wave_modes` (212), `test_wave_clear_all` (3), `test_wave_expr_reattach_1734` (35), `test_ase_saved_results_1705` (79), `test_ase_persist` (64), `test_issue_stamp` (102), `test_home_isolation` (123), `test_startup_quiz` (506), `test_registered_banner_1626` (10), `test_ase_simchoice_1395` (31), `test_fluid_capture_1817` (ALL PASS), `test_no_untitled_litter` (21).
- **`--logdir`, my five, 5 passed**: `test_wave_sharedx_user_strip_2082` (34), `test_wave_typed_x_kept_2083` (23), `test_wave_y_zoom_at_follow_2084` (18), `test_wave_undo_follows_view_2085` (33), `test_wave_undo_row_rule_2086` (16).

- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10v`: `terminators: 2 (want 2); hcases: 344 entries, last=headless/test_no_untitled_litter, dups=0; dcases: 286 entries, last=headless/test_no_untitled_litter, dups=0; quiz: complete=1 questions=309 dups=`.
  `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- No source file changed after `fam2.sh` started. The full regression was not run (the
  driver's).
- **Waits on load in this pass**: no wait of 60 seconds was needed, before the interruption or after the resume (`logs/waited.txt` holds the first cut's six and no more); none was needed in the cards' runs (the launcher wrote no `reh/logs/waits.log`); no start was made above 14.

**What I could not do**: R3 inside fifteen lines (above); the join rows (they need the merged
tree); defect card D1 as typed.

## Last pass

9 December 2026, 08:08 to 08:25. The rulings: `/home/analog/gbs15/R10/rulings10_V2.md` (S1 to
S4); the closing reader's report: `/home/analog/gbs15/driver/verify10_V2.md`. Nothing
committed; `snap.sh V 3` taken. The repair pass's source folder was kept FIRST, for the reds:
`/home/analog/gbs15/R10/V/cut2_src` (a copy of this copy's `src/` as the repair pass left it).

**S1: R3 is reversed; 2082 is the first cut's rule again.**

- **Came back from the first cut** (`snap_V1`): `wviewer::shared_graphs` and
  `wviewer::sharedx_keep` (each proc byte-equal to the first cut's: the two conditions read the
  first strip's kind, `xkindby user`); the 2082 suite's rows; the tip
  `wv-sharedx-your-first-strip-keeps-its-range`; issue 2082's text; and
  `tests/headless/test_wave_axes_dialog_1927.tcl` with row MX11 as I had turned it (the file is
  the first cut's).
- **Taken out** (the narrow rule of the repair pass, whole): `wviewer::xstale_mark` and
  `wviewer::xstale_is`; the mark in `wviewer::run_follow` (in the tab shown and the line for
  the other tabs' records; its early return is the first cut's again); the note of what the
  waveforms showed in `wviewer::follow_moved`'s first arm; the note in `wviewer::restore`; the
  word in `wviewer::seen_of`. `wviewer::restore` and `wviewer::seen_of` are byte-equal to the
  first cut's again. `/usr/bin/grep -c xstale src/wave_viewer.tcl` answers `0`; the suites,
  the quiz bank and the issue files hold the word nowhere.
- **Stayed from the repair pass, as it built them**: `wviewer::strips_follow` (R1 a: no window
  from a strip whose kind the user set), `wviewer::sw_stored_apply` (R1 b: 2083 only for a
  strip the plot does not fill), `wviewer::follow_moved`'s second arm (R2), and in
  `wviewer::run_follow` the `drop` block (R4) and two lines that note the analysis of the
  follow, `followst`.
- **One thing kept that the ruling's list names**: the note `followst` (set by
  `wviewer::run_follow`, read and set by `wviewer::follow_moved`'s second arm, dropped with
  the window in `wviewer::forget`). It is R2's: without it a reload of the same analysis with
  nothing shown would rewrite steps, which R2's ruling forbids and the reader measured
  (`p14.tcl` SAME). So the word `followst` in `wviewer::forget` stays, with the note it drops;
  it is no code of the narrow rule.
- The diff of `src/wave_viewer.tcl` against the first cut is now R1, R2 and R4 and nothing
  else (read line by line).

**Rows.**

| row | what it holds | red first |
|---|---|---|
| V2082-9 (new, display) | the closing reader's road (`Vv/p13.tcl` U): the card's road with one edit before the Ctrl-R (a strip added), then `u`, `u`, `U`, `U` by real keys: after the load and after every press the two strips nobody set show the whole sweep; the walk is the hand list's | RED on the repair pass's Tcl, `XSCHEM_SHAREDIR=/home/analog/gbs15/R10/V/cut2_src ... run_suites.sh test_wave_sharedx_user_strip_2082` (`logs/red3_d_c2.txt`): `{-9 -8} {-9 -8}` at the first `u` and at the first `U` |
| V2082-7 (rewritten, display) | the reader's O1 and O3 as the rule does them: a fresh window of the user's first strip is NOT handed on, in either kind, as made and in a viewer state read back; a range typed under Shared X is every strip's (the confirm card's steps) | red on the repair pass's Tcl in the same record (it shared there: `1e-09 .. 1e-08`, `2 .. 4`) |
| V2082-1, V2082-2 (the first cut's, both arms) | the two pure conditions | red on the repair pass's Tcl (4 checks: no mark, so the window was handed on) and on the Tcl before the round (the first cut's record) |
| V2082-8 (display) | two tabs | green on the repair pass's Tcl too; its red is the repair pass's (`logs/red2_d_notabs.txt`) |
| MX11 of `test_wave_axes_dialog_1927` (turned again) | old claim: "the linear strip below takes that window, 100 to 1e4"; new claim: the linear strip below, whose kind nobody set, is NOT handed the window (`1 .. 1e6`), and a second check keeps the unit rule the row was written for, the other way round (a linear first strip nobody set, the user's logarithmic strip below takes its window as the powers `2 .. 4`) | red on the Tcl before the round and on the repair pass's Tcl (the reader's record of the first cut) |

The record `logs/red3_d_c2.txt`: `test_wave_sharedx_user_strip_2082` against the repair pass's
Tcl, display arm: 7 FAILED (24 passed): V2082-1 (three), V2082-2, V2082-7 (two), V2082-9.

**S2, papers.** Issue 2082 is the first cut's text with: what the rule does on a fresh window
and in a state saved before (Limits, first two points; Open 1, with the narrow rule as the
other choice and what it would take); that the order of the two clicks decides (third Limit,
both halves); `u` and `U` (What it does now). Issue 2085's Limits have the run door's `u` (the
reader's `p14.tcl` HAND). The tip is the first cut's and is true of the rule on a fresh window
("The others show their own window; a range typed or zoomed under Shared X still moves them
all"). The file name of issue 2082 states the rule that is built.

**S3, cards** (section `## Cards`, rewritten): every card carries its own four start lines and
its own step to leave; C1 and C5 stand alone; C1 is the rule on a fresh window (part A the
reader's O1, part B its O3, each with its own start), a state saved before (no steps for a
hand), and the narrow rule as its other option; D1 says "no steps for a hand". **Run as typed
at 1366x768 on the last state**: L3 (`reh/logs/p_L3.txt`), C1 part A and part B (`p_C1a.txt`,
`p_C1b.txt`), C5 (`p_C5.txt`), and, beside the three asked for, the closing reader's road as
typed (`reh/sc/U3.tcl` copied; `p_U3.txt`): after Ctrl-R `v(out)` and `v(minus)` on `X 0 .. 12` with their curves; after `u` `v(out)` on `X 0 .. 12` with its curve (the repair pass: `X -9 .. -8`, empty); after `u` again and after `U` the same sweep. All five: exit 0, the recent list absent,
of `~/.xschem` only `geometry` newer, the copy equal to the tree's, the tree clean.

**S4, join** (section `## Join with S, F and P`, rewritten): the merged order in
`wviewer::history_step` as it stands; my procs as they are now (the two Shared X conditions
are the first cut's; `followst`; no mark); join row J6; the fixtures of J1, K3 and K5.

**Suites on the last state** (`fam3.sh`; one suite at a time through `rs.sh`, the load read
before each; records `logs/last3_d.txt`, `logs/last3_n.txt`, `logs/last3_l.txt`):

- **Display arm, 35 suites, 35 passed** (checks in brackets). My five: `test_wave_sharedx_user_strip_2082` (31), `test_wave_typed_x_kept_2083` (23), `test_wave_y_zoom_at_follow_2084` (18), `test_wave_undo_follows_view_2085` (33), `test_wave_undo_row_rule_2086` (16). The four older suites: `test_wave_axes_dialog_1927` (221), `test_wave_made_strip_x_2027` (22), `test_wave_axis_undo_and_follow_1971` (68), `test_wave_follow_at_reload_1987` (36). `test_wave_grid`, `test_startup_quiz` and the family: `test_wave_grid` (770), `test_startup_quiz` (591), `test_reload_row_with_no_curve_2021` (63), `test_wave_empty_strip_and_undo_1945` (70), `test_wave_fit_zoom_undo_1922` (161), `test_wave_noise_log_x_2024` (26), `test_wave_add_graph_undo` (32), `test_wave_axis_menu` (69), `test_wave_undo_view_1781` (50), `test_wave_split_keeps_axis_kind_1942` (79), `test_wave_subwindows` (610), `test_wave_tabs` (174), `test_ase_replace_keeps_1765` (274), `test_wave_axis_zoom` (371), `test_wave_zoom_steps_1917` (125), `test_wave_wheel_axis_1910` (137), `test_wave_ac_axes` (67), `test_phase_own_strip_2022` (45), `test_phase_rows_plot_1986` (189), `test_results_select` (378), `test_wave_overlay_latest_1780` (801), `test_wave_modes` (489), `test_wave_clear_all` (76), `test_wave_expr_reattach_1734` (76), `test_ase_saved_results_1705` (92), `test_ase_persist` (172).
- **No display, 41 suites, 41 passed.** My five: `test_wave_sharedx_user_strip_2082` (9), `test_wave_typed_x_kept_2083` (5), `test_wave_y_zoom_at_follow_2084` (4), `test_wave_undo_follows_view_2085` (10), `test_wave_undo_row_rule_2086` (3). The four older suites: `test_wave_axes_dialog_1927` (77), `test_wave_made_strip_x_2027` (9), `test_wave_axis_undo_and_follow_1971` (30), `test_wave_follow_at_reload_1987` (5). `test_wave_grid`, `test_startup_quiz`, the family and the fences: `test_wave_grid` (516), `test_startup_quiz` (506), `test_reload_row_with_no_curve_2021` (19), `test_wave_empty_strip_and_undo_1945` (29), `test_wave_fit_zoom_undo_1922` (40), `test_wave_noise_log_x_2024` (11), `test_wave_add_graph_undo` (22), `test_wave_axis_menu` (29), `test_wave_undo_view_1781` (8), `test_wave_split_keeps_axis_kind_1942` (26), `test_wave_subwindows` (302), `test_wave_tabs` (56), `test_ase_replace_keeps_1765` (78), `test_wave_axis_zoom` (200), `test_wave_zoom_steps_1917` (19), `test_wave_wheel_axis_1910` (18), `test_wave_ac_axes` (54), `test_phase_own_strip_2022` (24), `test_phase_rows_plot_1986` (189), `test_results_select` (378), `test_wave_overlay_latest_1780` (167), `test_wave_modes` (212), `test_wave_clear_all` (3), `test_wave_expr_reattach_1734` (35), `test_ase_saved_results_1705` (79), `test_ase_persist` (64), `test_issue_stamp` (102), `test_home_isolation` (123), `test_registered_banner_1626` (10), `test_ase_simchoice_1395` (31), `test_fluid_capture_1817` (ALL PASS), `test_no_untitled_litter` (21).
- **`--logdir`, my five, 5 passed**: `test_wave_sharedx_user_strip_2082` (31), `test_wave_typed_x_kept_2083` (23), `test_wave_y_zoom_at_follow_2084` (18), `test_wave_undo_follows_view_2085` (33), `test_wave_undo_row_rule_2086` (16).

- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10v`: `terminators: 2 (want 2); hcases: 344 entries, last=headless/test_no_untitled_litter, dups=0; dcases: 286 entries, last=headless/test_no_untitled_litter, dups=0; quiz: complete=1 questions=309 dups=`.
  `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- No source file changed after `fam3.sh` started. The full regression was not run (the
  driver's).
- **Waits on load in this pass**: no wait of 60 seconds was needed (`logs/waited.txt` holds the first cut's six and no more); none in the cards' runs; no start was made above 14.

**Not done**: nothing of S1 to S4. Beside them: cards L1, L2, L4, C2, C3, C4 and D2 were not
run again as typed (their roads have Shared X off; the last pass changed the two Shared X
conditions and took the mark out).
