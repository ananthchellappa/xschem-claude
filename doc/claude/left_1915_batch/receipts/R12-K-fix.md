# R12-K: the Waveforms window's wheel and arrow keys on two scales, and the doors that read with the selected result out of reach (issues 2187, 2188)

Builder's receipt, twelfth round, item K. Copy `/home/analog/g12k` (a linked worktree at the
round's base `5482231da`); probes, logs and the rehearsal in `/home/analog/gbs15/R12/K/`. Nothing
committed. Both issue numbers are used.

**Four passes.** The fourth, a SMALL pass on the second closing reader's report
(`/home/analog/gbs15/driver/verify12_Kc2.md`; rulings `/home/analog/gbs15/R12/rulings12_Kc2.md`,
M1 to M3), took two things of the last pass back to the narrower rule:
`## Small pass (rulings12_Kc2)` at the very end; cards C4, O2 and O6 (new) and the driver's
list are brought up to it in place, and where `## Last pass (rulings12_Kc)` says L3 is built
or that the eight figures count between any two strips, the small pass's section rules.
The third, the LAST pass, built the closing reader's rulings
(`/home/analog/gbs15/R12/rulings12_Kc.md`, L1 to L6; report
`/home/analog/gbs15/driver/verify12_Kc.md`): `## Last pass (rulings12_Kc)` at the very end says
what was built, the rows, the runs and the table of the tolerance; the proc list below, cards
C4, O5 (new) and L1, `## Join` and `## What the driver must decide` are brought up to it in
place. The first was handed back at 08:54. The second reader's report
(`/home/analog/gbs15/driver/verify12_K1.md`) and the driver's rulings
(`/home/analog/gbs15/R12/rulings12_K1.md`, R1 to R4) were built in a repair pass on the same
copy; `## Repair pass (rulings12_K1)` at the end says what was built, the rows and the runs.
The list below, the cards (C4, O2 to O4, L1, L2), `## Join` and `## What changed that nobody
asked for` are rewritten in place and say what is true now; the other sections of the first
pass stand as written then, and where the repair pass changed what they describe they say so.

**Procs changed or added (full names). No C function is changed: `src/callback.c` and
`src/draw.c` are untouched.**

- `wviewer::x_step_hands` (new, `src/wave_viewer.tcl`): where a step is the pointed strip's and
  is handed over
- `wviewer::x_handed` (new, `src/wave_viewer.tcl`): a window as another strip stores the same
  span, by `wviewer::x_unit`; since the repair pass with the lowest positive X of the target's
  result (a fifth argument, R2)
- REPAIR PASS, new in `src/wave_viewer.tcl`, between `wviewer::x_handed` and the comment of
  `wviewer::axis_wheel_window`: `wviewer::x_with_tol`, `wviewer::x_one_window`,
  `wviewer::strip_results`, `wviewer::x_with` (pure), `wviewer::x_low` (the lowest positive X of
  a strip's result, kept per file; a namespace variable `wviewer::xlow_memo`),
  `wviewer::x_withs` (the strips that are with the pointed one)
- LAST PASS, new in `src/wave_viewer.tcl`: `wviewer::x_no_log_place` (before the comment of
  `wviewer::x_handed`), `wviewer::x_with_figs` and `wviewer::x_end_tol` (beside
  `wviewer::x_with_tol`), `wviewer::db_xlow` (before the comment of
  `wviewer::made_strip_own_x`, after `wviewer::db_xrange`); changed: `wviewer::x_handed` (its
  clamp), `wviewer::x_one_window` (two more arguments), `wviewer::x_with`, `wviewer::x_low`
  (asks `wviewer::db_xlow`)
- `wviewer::wheel_zoom` (`src/wave_viewer.tcl`): the order of its loop over the strips and the
  two X arms; since the repair pass the hand-over only for the strips of `withs`
- `wviewer::pan_x` (`src/wave_viewer.tcl`): the order of its loop and its one X step; the same
- REPAIR PASS: `ase::result_view_reset` (`src/ase.tcl`): six lines, the question of what the
  window last painted (R3)
- `wviewer::overlay_latest` (`src/wave_viewer.tcl`): one question before its read, one call
  after it
- `ase::ui::sel_away_say` (new, `src/ase_window.tcl`, right after
  `ase::ui::lbl_reload_sel_away`)
- `ase::ui::plot_outputs`, `ase::ui::dp_finish`, `ase::ui::pd_finish` (`src/ase_window.tcl`):
  one question before the read and one call after it, each
- `src/startup_quiz_bank.tcl`: `wv-zoom-on-log-strip-other-strips` (its `why` no longer says
  that the wheel is not built; one more clause in its proof),
  `wv-wheel-on-two-scales-steps-pointed-strip` (new, topic `Waveform viewer Log X`: two of six
  after it), `plot-doors-say-the-selected-result-is-gone` (new, topic
  `Waveform viewer sentences`: five of six after it). Both new ones are multiple choice, so the
  share of false statements among the true/false ones is as it was.
- LAST PASS: `tests/headless/test_wave_grid.tcl`, its list `gzr_borrow` (the fence `GZP33`
  names every proc that borrows a database; `wviewer::db_xlow` is one)
- suites: `tests/headless/test_wave_wheel_two_scales_2187.tcl` (new),
  `tests/headless/test_plot_selected_gone_2188.tcl` (new); `tests/run_regression.tcl` (two lines
  in each list, before `test_no_untitled_litter`)
- papers: issues 2187 and 2188 (new); one line each in issues 2141 (its "What it does now" and
  its Open 3) and 2139 (its first Limit and its Open 1), their stamps' counts taken down by one;
  one bullet in `doc/claude/TEST_LESSONS.md`, section 1

## What is built

### Issue 2187 (card `in-the-waveforms-window-the-wheel-and-the-arrow-keys-step-each-strip-by-itself`, `build`): built

Where a sub-window holds a logarithmic and a linear strip, a wheel notch (Shift, Ctrl,
Ctrl-Shift) or an arrow key (Left, Right) steps the strip under the pointer exactly as before,
and every strip of that sub-window that was WITH it (on its span before the step; first pass:
every other strip) is handed the pointed strip's new window in its own scale; a strip that was
not steps by itself, as before the round (repair pass, R1). Strips of one scale: as before. Shared X on with the plain strips first: as before (the
first strip's step is every strip's). Shared X on with the first strip of the user's own kind:
the rule holds (the state the card measured at up to 54 %). A Ctrl-wheel notch is one undo step
for the whole window, and a burst is one step, as before. The zoom keys `Z` and Ctrl-z and View
> `Zoom In` / `Zoom Out` are the same function and follow.

**The hand-over is the one the viewer has**: `wviewer::x_unit`, the conversion Shared X makes at
every rebuild (`wviewer::shared_graphs`) and `wviewer::zoom_to` makes for a typed window
(`wviewer::zoom_wins_shared`), with the same answer for a span that has no place (the strip is
left on its window, nothing is said), which is also what `graph_x_hand()` of the engine answers
at the box and the pan. No second conversion is written. The engine's doors are not used for
the wheel: the viewer's wheel writes the model and rebuilds (issue 1917's rules for what is
frozen and what stays automatic), the engine's doors write the rects; moving the wheel onto the
engine's doors would have changed its undo step and what it freezes.

How: `wviewer::wheel_zoom` and `wviewer::pan_x` ask `wviewer::x_step_hands` once. Where it says
1 the loop visits the pointed strip first, keeps the window it worked out (`handw`), and for
every other strip takes `wviewer::x_handed` in the place of that strip's own step. Everything
after the loop is as it was (`wviewer::set_graphs`, `wviewer::view_x_step`,
`wviewer::regenerate`).

### Issue 2188 (card `with-the-saved-result-out-of-reach-the-plot-button-and-a-direct-plot-read-the-last-run-without-a-word`, `say-there-too`): built

With the selected saved result out of reach, the plot button, a Direct Plot, a Plot Difference
and Alt-Shift-P (File > `Overlay Latest`) say, once the viewer has read something else, the line
Ctrl-R says, word for word, and the ASE-L window's title bar and status bar stop naming the
saved result, as after Ctrl-R. The selection stays; the folder put back, the same door reads the
saved result again and both bars name it. Nothing is said where nothing was read.

How: each door asks `ase::ui::reload_sel_gone` before its read (the one question of issue 2139,
unchanged) and calls `ase::ui::sel_away_say` after a read: the words are
`ase::ui::lbl_reload_sel_away`'s (unchanged), the mark is `ase::ui::viewaway_note` (unchanged).
`wviewer::reload` is not touched: it keeps its own lines, and row `P2188-<n> ...THE SAME
SENTENCE AS CTRL-R` compares the door's line with the one Ctrl-R says next in the same state.

## Today, measured first (COMMON 24)

Both cards' `Today` hold. Measured on the tree of before the round, `/home/analog/g11z` (its
binary and its Tcl; my suites started from my copy's root with
`XSCHEM=/home/analog/g11z/src/xschem`, the scratch folders under my copy):

- 2187 (`logs/notes_before.txt`; the measure is issue 2141's): one Shift-wheel notch 0.707 % with
  the pointer on a linear strip and 0.833 % on the logarithmic one; one Ctrl-wheel notch in
  3.09 %, out on the logarithmic strip 2.2 %; ten Ctrl-wheel notches in 15.5 %; Shared X on with
  an AC result's first strip put on `Linear X`: 53.8 % at one Shift-wheel notch, 52.5 % at one
  Ctrl-wheel notch. After the change every one of these reads below 1e-12 %
  (`logs/notes_after.txt`).
- 2188: at each of the four doors `{} {1 1} lastrun 1`: nothing said, the title bar and the
  status bar naming `tranres`, the last run read, the pick kept.

## Rows and how each was seen red

Both suites were run first on the code of before the round: the binary and the Tcl of
`/home/analog/g11z`, started from my copy's root as
`XSCHEM=/home/analog/g11z/src/xschem tests/headless/run_suites.sh <suite>` on the display arm
(the suite files and their scratch folders are my copy's; `git -C /home/analog/g11z status
--short` is empty after it). Logs: `/home/analog/gbs15/R12/K/logs/before2_2187_display_g11z.log`,
`before3_2187_display_g11z.log` (after the last rows were added) and
`before_2188_display_g11z.log`.

**`test_wave_wheel_two_scales_2187`** (red there, green here):

- `K2187-A` (both arms), five rows: the two pure procs are not there.
- `K2187-1`: one Shift-wheel notch on a linear strip (`{1 1 0}`: the logarithmic strip off the
  span); one notch the other way on the logarithmic strip, the box made anew; ten notches on the
  second linear strip.
- `K2187-2`: the key Right on a linear strip; the key Left on the logarithmic strip, the box
  made anew; three more presses on two strips.
- `K2187-3`: one Ctrl-wheel notch in on a linear strip; one out on the logarithmic one; ten in
  then ten out; ten in on the logarithmic strip then three out on a linear one.
- `K2187-4`: the X-only zoom (Ctrl-Shift-wheel) in on a linear strip and in on the logarithmic
  one; the zoom key `Z`.
- `K2187-5`: the strips after a Ctrl-wheel notch that one `u` takes back (the `u` and `U` halves
  were right before and stay so); a burst of five notches.
- `K2187-6`: Shared X on, the first strip of the user's own kind.
- `K2187-9`: the first sub-window's strips on one span (its second sub-window stood still
  before too).
- `K2187-10`: strips of two scales on different spans before the notch (`{1 0 1}` stayed
  `{1 0 1}`).
- `K2187-L` (`--logdir`): seen red on the Tcl of before in the same way (the replayed lines end
  on the session's windows there too, but not on one span).
- Green before and after, on purpose (what must stay): `K2187-7` (strips of one scale: each by
  its own window, at Shift-wheel and at Ctrl-wheel; Shared X on with the plain strips first: the
  first strip's own step), `K2187-8` (a zoom out past time zero: the logarithmic strip stands on
  a finite window, nothing is said), the fixture rows and the rows `no error in the background`.

**`test_plot_selected_gone_2188`** (red there, green here):

- `P2188-A` (both arms), four rows: `ase::ui::sel_away_say` is not there.
- `P2188-1` to `P2188-4`, the first row of each (the plot button, a Direct Plot, Alt-Shift-P, a
  Plot Difference): `{} {1 1} lastrun 1` in the place of the line and `{0 0}`.
- `P2188-5` (said at every press), `P2188-7` (a Direct Plot over a picked file that is gone),
  `P2188-8` (a folder without rights at the plot button).
- Green before and after, on purpose: `...THE SAME SENTENCE AS CTRL-R` reads Ctrl-R's own line;
  `...THE FOLDER PUT BACK` (issue 2139's rule that the name comes back at a read); `P2188-6`
  (nothing read: nothing said; the title and the pick stay); the plot button's own line for a
  picked file that is gone and no second line (`P2188-7`, first row); `...THE CURE FOLLOWED`.

Acceptance rows read what the user sees after their next action: the X windows drawn on every
strip (the rects), the Command window's lines (the two `echo` doors), `wm title` of the ASE-L
window and the text of its status bar, the file the viewer read last.

## What I ran

One process tree at a time, every start behind `sh /home/analog/gbs15/R12/ok_to_run.sh` and at
`nice -n 15 ionice -c 3`, from my copy's root, as
`env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh [--nogui|--logdir] <suite>`
(a private Xvfb at 1920x1080 under openbox). The guard made two starts of the last pass wait
(180 s and 60 s, `logs/f1.waits`: another session's whole regression was running, the load
average stood at 23) and no other. The runner is `/home/analog/gbs15/R12/K/runarm.sh`; its verdict lines are in
`/home/analog/gbs15/R12/K/logs/p1.verdicts` (the whole list, after the build) and
`logs/f1.verdicts` (after the last edit: one guard in `wviewer::wheel_zoom`, the last rows of
the two suites, the quiz and the papers) and `logs/f2.verdicts` (`test_startup_quiz` on the
display arm once more: in `f1` its row `A9` was red, the new question's explanation and one
option being over the budget, 434 of 420 and 120 of 110 characters; shortened, then green on
the three arms), `logs/f3.verdicts` (`test_issue_stamp` on the display arm after the last line
written in an issue file) and `logs/g1.verdicts` (the thirteen suites whose display run in `p1`
ended before or at the last edit of `src/wave_viewer.tcl`, 08:17:50, and that `f1` did not
name: run again on the display arm, so that every cell of the table is a run on the code as it
is handed back), each suite's launcher output beside them. `src/ase_window.tcl` was last
written at 08:07:11, before `p1` began.

The figures are checks passed; where a suite ran in both passes the later run is shown. The
family of the brief, the fences of COMMON 15, 47 and 55, and every suite a grep of `tests/`
found for the procs I changed (`wheel_zoom`, `pan_x`, `zoom_step`, `overlay_latest`,
`plot_outputs`, `dp_finish`, `pd_finish`, `reload_sel_gone`, `viewaway`) and for the words
`selected result` (COMMON 68). The suites the grep found were run on `--nogui` and the display;
the family, the fences and my two suites on all three arms.

| suite | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| `test_wave_wheel_two_scales_2187` | 6 | 40 | 41 |
| `test_plot_selected_gone_2188` | 5 | 36 | 36 |
| `test_wave_zoom_other_scale_2141` | 10 | 72 | 75 |
| `test_wave_axes_form_strip_2142` | 3 | 64 | 67 |
| `test_wave_wheel_axis_1910` | 18 | 137 | 137 |
| `test_reload_selected_gone_2139` | 14 | 41 | 41 |
| `test_replace_plot_step_2140` | 7 | 21 | 21 |
| `test_tab_back_rows_rule_2138` | 2 | 29 | 29 |
| `test_plot_no_row_cells_2137` | 8 | 22 | 22 |
| `test_wave_sharedx_user_strip_2082` | 9 | 34 | 34 |
| `test_wave_log_strip_own_x_2073` | 5 | 14 | 14 |
| `test_home_isolation` | 123 | 123 | 123 |
| `test_ase_saved_results_1705` | 79 | 92 | 92 |
| `test_registered_banner_1626` | 10 | 10 | 10 |
| `test_wave_grid` | 520 | 774 | 774 |
| `test_no_untitled_litter` | 21 | 21 | 21 |
| `test_ase_simchoice_1395` | 31 | 31 | 31 |
| `test_fluid_capture_1817` | PASS: ALL PASS | PASS: ALL PASS | PASS: ALL PASS |
| `test_wave_axis_zoom` | 200 | 374 | not run |
| `test_wave_subwindows` | 302 | 610 | not run |
| `test_wave_zoom_steps_1917` | 19 | 125 | not run |
| `test_wave_fit_zoom_undo_1922` | 40 | 161 | not run |
| `test_wave_cursor_crossdb` | 93 | 93 | not run |
| `test_wave_overlay_latest_1780` | 167 | 801 | not run |
| `test_ase_plot_outputs` | 131 | 295 | not run |
| `test_wave_reload_1766` | 8 | 43 | not run |
| `test_wave_follow_at_reload_1987` | 5 | 36 | not run |
| `test_wave_other_doors_no_curve_2064` | 6 | 50 | not run |
| `test_wave_undo_row_rule_2086` | 4 | 51 | not run |
| `test_noise_other_doors_2148` | 1 | 33 | not run |
| `test_wave_made_strip_x_2027` | 9 | 22 | not run |
| `test_wave_axes_dialog_1927` | 77 | 221 | not run |
| `test_append_plot_undo_2072` | 4 | 29 | not run |
| `test_wave_undo_view_1781` | 8 | 50 | not run |
| `test_ase_replace_keeps_1765` | 78 | 274 | not run |
| `test_wave_viewer` | 59 | 535 | not run |
| `test_issue_stamp` | 102 | 102 | 102 |
| `test_startup_quiz` | 641 | 726 | 726 |

38 suites, every verdict shown is a PASS. The three cells that are not a count are
`test_fluid_capture_1817`'s: its banner carries no count. The one red of the passes (the quiz on
the display arm in `f1`, row `A9`) is not in the table: the later run of that cell is.

Not run, and why: `test_wave_markers` (it times out under `run_suites.sh` on either display,
issue 1488, before this change too); the whole regression (the driver's). A few suites the grep
for `dp_finish` and `plot_outputs` names were left out because they drive the Direct Plot's
pick mode, the schematic's rectangle or the persisted state and reach my three lines only
through rows the suites above already run (`test_ase_cosim`, `test_ase_current_repair`,
`test_ase_log_seam_0207`, `test_ase_plot`, `test_ase_terminal_pick_1724`,
`test_cmdmode_descend_0201`, `test_noise_run_plots_2147`, `test_pin_marker_1724`,
`test_select_label_text_1904`, `test_sod_*`, `test_wave_clear_all`, `test_wave_crossdb_trace`,
`test_wave_modes`, `test_ase_persist`, `test_ase_window`, `test_ase_param_row_handover_2074`,
`test_ase_plot_row_cure_2023`, `test_phase_rows_plot_1986`, `test_run_keyboard_stays_2121`,
`test_wave_ac_axes`, `test_wave_noise_log_x_2024`): they are the whole regression's.

The `skip:` lines of my two suites (COMMON 75): on `--nogui`, `K2187-1 to K2187-10 and K2187-L
need a display` and `P2188-1 to P2188-8 need a display`; on the display arm without the session
log, `K2187-L rows -- the session log is off here`: that band ran on `--logdir` (one check
more there than on the display arm). `P2188-8` needs a user whose folders can be locked: it ran
(no `skip:` line for it on the display arms).

After the runs: `git status --short` of my copy lists my files alone (below); no file whose name
holds `~` is new in the copy outside the launchers' own `.scratch` folders, which they remove;
`git -C /home/analog/g11z status --short` is empty.

### The rehearsal (the user's form, off screen)

`/home/analog/gbs15/R12/K/reh/start.sh` (the eleventh round's harness, my copy as the tree): a
fresh copy of the user's settings as the earlier rounds copied them (no recent list,
`set num_threads=2`, the Tip of the day on), a scratch copy of `sky130A` inside that throwaway
home with links to my copy's `src` and `xschem_libs_newsym`, the start line
`./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent
--netlist_path <root>/sim` from that root, on a private Xvfb under openbox; Tools >
`Launch ASE-L`, Session > `Load State`, `ngspice_state1`; a real run (the simulator is
`/home/analog/gbs15/R9/simbin/ngspice`, with `set num_threads=2` in the throwaway home); menus invoked, real pointer events,
the wheel as buttons 4 and 5 with their modifier state, real keys. The throwaway home is removed
after each start. Probes `reh/sc/K.tcl` (both cards in one start, at 1366x768 and at
1920x1080: `reh/logs/K1366.txt`, `K1920.txt`, pictures in `reh/shots/`), and `reh/sc/L1.tcl`
and `reh/sc/L2.tcl` (each look card alone from a fresh start, by its own steps, at 1366x768:
`reh/logs/L1_1366.txt`, `L2_1366.txt`).

- The wheel (`K.tcl`, both sizes): after a right-button box on the first of three strips (the
  third on `Log X`), a Shift-wheel notch on the first strip, one the other way on the
  logarithmic strip, the keys Right and Left, a Ctrl-wheel notch on the logarithmic strip, `u`,
  `U`, ten Ctrl-wheel notches in on the first strip and ten out on the logarithmic one, a
  Ctrl-Shift-wheel notch on the middle strip, and a Shift-wheel notch with Shared X switched
  on: twelve readings of the three strips, every one `EVERY STRIP ON ONE SPAN=1`, at both
  sizes. The undo depth goes up by one for the single notch and by one for each burst of ten.
- The doors (`K.tcl`, both sizes): `tranres` saved and selected, Ctrl-R: the title reads
  `Analog Sim Environment test_ac — tranres (unsaved)`, the status bar `State: (unsaved) —
  tranres`. `mv <root>/sim/saved <root>/sim/saved_away` in a terminal. Alt-Shift-P: the Command
  window gains `wviewer: the selected result 'tranres' is gone: saved is no longer in
  <root>/sim; the last run was read instead: test_ac_ase.raw (tran)` and then `wviewer: overlaid
  test_ac_ase.raw (tran): 4 traces added beside the earlier versions. Ctrl-R goes back to one
  version of each.`; the title reads `Analog Sim Environment test_ac (unsaved)`, the status bar
  `State: (unsaved)`. The plot button: the same line again (after the row's own older line about
  `phout`), the two bars the same. A Direct Plot (Results > `Direct Plot`, one click on a wire
  of `out`, Escape): the same line again. The folder moved back, the plot button: nothing said
  of it, and the title reads `… — tranres (unsaved)` again.
- At that moment (picture `reh/shots/K1366_K_s24.png`) the Command window lies under the other
  windows: what is in view is the title and the status bar without the name (card O1).
- Look card L1 by its own steps (`L1.tcl`, 73 lines, exit 0): seven readings of the three
  strips, every one `EVERY STRIP ON ONE SPAN=1`: after the box `2.4541e-08 .. 5.6206e-08`, after
  the Shift-wheel notch `2.6124e-08 .. 5.7789e-08`, after the key Left on the logarithmic strip
  `2.5107e-08 .. 5.554e-08` and after Right the window of before; ten Ctrl-wheel notches in on
  the logarithmic strip `3.5567e-08 .. 3.8732e-08` (undo depth up by one), ten out the window
  of before (up by one again), `u` the zoomed window again on every strip. Picture
  `reh/shots/L1_1366_L1_s4.png`.
- Look card L2 by its own steps (`L2.tcl`, 37 lines, exit 0; its first start stopped at my
  probe's own fault, a helper called before the viewer was looked up, and was run again):
  Results > `Select…`, the row, `Select` (the form says `Selected tranres (tran).`), `Close`;
  Ctrl-R; the folder moved; the plot button: the line, the two bars without the name; the folder
  back; the plot button: the two bars name `tranres` again and nothing is said of a result that
  is gone. Picture `reh/shots/L2_1366_L2_s5.png`.

## Join

- **`src/wave_viewer.tcl`** (N1 committed in `/home/analog/g12n1`, A committed in
  `/home/analog/g12a`; read, never written). My hunks, by proc: (1) two new procs,
  `wviewer::x_step_hands` and `wviewer::x_handed`, with their comment, between
  `wviewer::step_ends` and the comment of `wviewer::axis_wheel_window`; (2) in
  `wviewer::wheel_zoom`: the line `for {set t $swf} {$t <= $swl} {incr t} {` of its main loop is
  now `foreach t $order {` with eleven lines above it that make `stepper`, `hands`, `handw` and
  `order`; in its `x` arm and in its body arm the one line that worked a strip's window out is
  wrapped in `if {$hands && $t != $stepper} { … x_handed … } else { … ; if {$hands} { set handw $w } }`;
  one line `if {$hands} { set yshown [lsort -integer $yshown] }` after the loop; (3) in
  `wviewer::pan_x` the same three changes (its strip is `gi`); (4) in `wviewer::overlay_latest`
  five lines before `set src [wviewer::reload_source $token]` and six lines after
  `set read 1`. **No binding and no menu entry is added or changed**: the key table
  (`wviewer::install_default_binds`), `wviewer::arrow_pan`, `wviewer::wheel`,
  `wviewer::wheel_bind` and `wviewer::zoom_step` are untouched, so nothing of mine stands beside
  N1's lines for Alt-Shift-D. N1's hunks are at `wviewer::keep_strips` and its neighbours,
  `wviewer::strip_drag_release`, `wviewer::install_default_binds` and `wviewer::build_menubar`;
  A's at `wviewer::sweep_token`, `wviewer::validate_rpn`, `wviewer::result_name`,
  `wviewer::expr_lost_msg`, `wviewer::expr_lost_why`, `wviewer::add_trace_dialog`,
  `wviewer::add_trace_ok`: none inside or beside a hunk of mine (compared by the hunk headers of
  `git diff 5482231da` in each copy). **A unit that adds a gesture which steps the X of a
  sub-window's strips one by one asks `wviewer::x_step_hands` and hands the pointed strip's
  window through `wviewer::x_handed`, as these two do.**
  REPAIR PASS, the same file: (5) six new procs with their comment between `wviewer::x_handed`
  and the comment of `wviewer::axis_wheel_window` (`wviewer::x_with_tol`,
  `wviewer::x_one_window`, `wviewer::strip_results`, `wviewer::x_with`, `wviewer::x_low` with
  the namespace variable `wviewer::xlow_memo`, `wviewer::x_withs`); (6) `wviewer::x_handed`
  takes a fifth argument `low` and five lines for it; (7) in `wviewer::wheel_zoom` and in
  `wviewer::pan_x` one line `set withs [...]` before `set order {}`, and the two tests of the
  hand-over read `&& [dict exists $withs $t]`, the calls pass `[dict get $withs $t]`, and
  `handw` is kept for the pointed strip alone (`$t == $stepper`, `$t == $gi`). **What a merged
  function must keep: the pointed strip worked out FIRST, `withs` asked BEFORE the loop (it
  reads the windows the strips show), a strip that is not in `withs` stepped by its own
  formula, `yshown` sorted after the loop.**
  LAST PASS, the same file, nothing outside my own procs: (8) `wviewer::x_no_log_place` new,
  right before the comment of `wviewer::x_handed`; (9) `wviewer::x_handed`'s clamp reads
  `[wviewer::x_no_log_place $w]` and returns `{}` for a window with no place at all;
  (10) `wviewer::x_with_figs`, `wviewer::x_end_tol` new after `wviewer::x_with_tol`;
  `wviewer::x_one_window` takes `lg` and `cross`; `wviewer::x_with` passes them (the lines of
  the strip that waits were taken out again by the small pass, and `wviewer::x_end_tol` then
  lost its third argument); (11) `wviewer::db_xlow` new, between the end of
  `wviewer::db_xrange` and the comment of `wviewer::made_strip_own_x` (no hunk of N1 or A
  there: checked against `/home/analog/g12t`, see the last section); `wviewer::x_low` asks it.
  `wviewer::wheel_zoom` and `wviewer::pan_x` are NOT touched by the last pass.
  LAST PASS, `tests/headless/test_wave_grid.tcl`: the fence's list `gzr_borrow` (row `GZP33`:
  every proc that loads or switches data is classified) gains `wviewer::db_xlow` beside
  `wviewer::db_xrange`, with one comment under it. Item N1 changed that suite elsewhere (its
  `wvproc_body`, `gx_must`, the `GH2` rows); **the merged list names both procs.**
  No name of mine is defined in another copy
  (`g12n1`, `g12a`, `g12n2`, `g12h`, `g12g`, `g12j`, `g12c`, `g12b`, `g12d`, `g12f`, `g12m`:
  0 definitions each); `wviewer::x_same` is an OLDER proc of this file and is not mine (my
  first name for `wviewer::x_one_window` replaced it for eleven minutes of the pass: F2 of this
  receipt).
- **`src/callback.c`**: not changed. `waves_callback()`, `waves_put_x()` and the `graph_`
  functions of `src/draw.c` are as item R of the eleventh round left them; N2's press paths
  (`action_pos()`, `action_follows_crosshair()`, `handle_button_release()`) are not near anything
  of mine. The wheel and the arrow keys of the Waveforms window never reach the engine's arms
  (they are bound in Tcl), which is why the cure is in Tcl alone.
- **`src/ase.tcl`** (REPAIR PASS, R3; H `afd265212`, G `ecbc1d6d3` and J `05478f268` changed
  this file; read, never written): ONE hunk, inside `ase::result_view_reset`: eleven lines
  after `catch {set was [ase::result_view $key]}` (a comment, `set painted {}` and the read of
  `::ase::ui::viewpainted`), and `|| $painted ne {}` in the condition of its repaint. H's hunks
  are at the `ase::meas_*` procs, `ase::output_known_nodes`, the `ase::campaign_*` procs and
  `ase::optexport*`; G's at the `ase::hier_*` procs and `ase::with_design_current`; J's one hunk
  follows `ase::bus_save_why`: none in or beside `ase::result_view_reset` (the hunk headers of
  `git diff 5482231da <commit> -- src/ase.tcl` in each copy). Nothing is added to
  `src/ase_window.tcl` for it: the record `ase::ui::viewpainted` is read where it stands.
- **`src/ase_window.tcl`** (N2, H, A and J `05478f268` committed; G `ecbc1d6d3` touches neither
  this file nor `src/wave_viewer.tcl`: corrected after the second reader's F9; read, never
  written). The repair pass adds nothing to this file. My hunks, by proc: `ase::ui::sel_away_say` new, right after
  `ase::ui::lbl_reload_sel_away`; `ase::ui::plot_outputs`: four lines at its head (before
  `set gone [ase::ui::plot_picked_gone $key]`) and six lines after the `if {$gone ne {}} { … }`
  that follows `lassign [ase::ui::plot_read_since $key $ms0] read shown`; `ase::ui::dp_finish`:
  three lines before `if {$rf ne {}} {` and three lines after
  `set read [expr {$kept || [wviewer::hold_settle $key]}]`; `ase::ui::pd_finish`: three lines
  after `set pkept 0` and four lines after `set pread [expr …]`. N2's procs
  (`ase::ui::sod_click`, `ase::ui::sod_prompt_now`, `ase::ui::pd_click`), J's
  (`ase::ui::tip_show`, `ase::ui::rsel_tip_show`, `ase::ui::bus_save_cell`,
  `ase::ui::bus_saves_say`, `ase::ui::populate`, `ase::ui::chana_ok`, `ase::ui::load_state_ok`,
  `ase::ui::confirm_safe_default`), H's and A's hunks: none in or beside a proc of mine (by the
  hunk headers; N2's nearest hunk is in `ase::ui::pd_click`, about a hundred lines above mine in
  `ase::ui::pd_finish`). Batch 2's item W owns `ase::ui::dp_noise_words` and
  `ase::ui::plot_unknown_words`: untouched, and my line in `ase::ui::dp_finish` stands above the
  loop that calls them. **A unit that adds a door which makes the viewer read the session's
  result asks `ase::ui::reload_sel_gone` before the read and calls `ase::ui::sel_away_say` after
  it, as these four do.**
- **`src/startup_quiz_bank.tcl`**: one hunk, the `why` and the proof of
  `wv-zoom-on-log-strip-other-strips` and two new entries right after it (N1's hunk is about
  fifty lines above, no meeting). REPAIR PASS: the `why` of that entry and of
  `wv-wheel-on-two-scales-steps-pointed-strip` reworded, the latter's proof reads the new call
  (`... $handw [dict get $withs $t]]`) and `wviewer::x_with`, and the proof of
  `plot-doors-say-the-selected-result-is-gone` gains one clause on `ase::result_view_reset`.
  After a join:
  `echo 'puts [info complete [read [open src/startup_quiz_bank.tcl]]]' | tclsh` says 1 here.
- **`tests/run_regression.tcl`**: two lines in each list directly before
  `"headless/test_no_untitled_litter"]`, where every item of the round adds its own: a textual
  join by construction (keep all, `test_no_untitled_litter` last).
- **`doc/claude/TEST_LESSONS.md`**: one bullet in section 1, above the bullet `A helper that
  rests on where a form opens` (hunk `@@ -462,6`); N2's hunk at the end of that section
  (`@@ -489,6`) does not meet it.
- **Issues 2141 and 2139**: one or two lines added to each, the old text kept; their stamps now
  read `tree=5482231da stamped=2026-12-11` with the count one lower (2141: 4, 2139: 1). Issues
  2187 and 2188 carry `tree=5482231da`: the driver's stamp pass names the landed commit.
- **An older look card that this change makes untrue** (COMMON 90): look L1 of the eleventh
  round's item R (`doc/claude/left_1915_batch/receipts/R11-R-fix.md`, `### Look`) ends "**Do not
  judge the wheel here**: a wheel notch still steps each strip by itself (card D3)." New words
  for that place: "A wheel notch with Shift or Ctrl held, and the keys Left and Right, now keep
  both strips on one span (issue 2187)." The tip `wv-zoom-on-log-strip-other-strips` said the
  same and is corrected here. `grep -rn 'step each strip\|steps each strip'` over `doc/claude`,
  `src` and `tests` finds, beside these, only the eleventh round's receipts and ledger, which
  are records.
- **Rows named with the item's letter**: `K2187-…` and `P2188-…`; no row is added to another
  item's suite.

## Decisions that are the user's

ONE list of the item's cards. Nothing was built beyond the two answers; where a card left a
choice, the narrower reading is built and the choice is a card here.

### Confirm (a choice I had to make to build at all)

- **C1 (issue 2187, Open 1). With Shared X on and the first strip of your own kind, the strip
  under the pointer steps and hands its window over.** The card's words are "Shared X on, as
  now"; in the state its `Today` measured with Shared X on (an AC or a noise result whose first
  strip is put on `Linear X`) the strips part by up to 54 % a notch, and the brief asks that the
  ends agree there after the change. Built: the rule holds there (row `K2187-6`: 53.8 % and
  52.5 % before, one span after). The other way: nothing changed with Shared X on at all.
- **C2 (issue 2187, Open 2). With Shared X on and the plain strips first, the step stays the
  FIRST strip's own, also with the pointer on the logarithmic strip.** As before: every strip
  takes the first strip's window at the rebuild, so the notches agreed and the code path is not
  touched (row `K2187-7`). The other way: the pointed strip's step there too. It would change
  what a notch does in a state where nothing was wrong; it would also cure finding F1 below.
- **C3 (issue 2187, Open 3). The zoom keys `Z` and Ctrl-z and View > `Zoom In` / `Zoom Out`
  follow the same rule.** They are the Ctrl-wheel's step by another door (one function,
  `wviewer::wheel_zoom`); leaving them out would have needed a second road through it (row
  `K2187-4`). The other way: the wheel and the arrow keys alone.
- **C4 (issue 2187, Open 4), REWRITTEN by the ruling R1. The window is handed only to the
  strips that were WITH the pointed strip before the notch** (on its span to a millionth of the
  window, and between a `Log X` strip and a linear one to the larger of that and what the
  engine's eight written figures can differ by, so that the state after a box or a pan that
  LEFT the strips on one span counts, also a narrow one late in the run: the rulings L1 and
  M2; the start of a plot counts: the linear strips from zero, the `Log X` strip from the
  run's lowest time). A strip on a window of its own steps by itself, as before the round:
  a window typed in Graph > `Axes...`, a strip of another result (a noise or an AC result
  beside the transient), the strips with curves when the pointer is over an empty strip. The
  other way, as first built: every strip of the sub-window is put on the pointed strip's span
  (it wrote a time window onto a strip of frequency, replaced a typed window with no `u` after
  a pan, and threw the curves out of view from an empty strip: the second reading's F1, F4,
  F5). Rows `K2187-10` to `K2187-13`.
- **C5 (issue 2188, Open 1). A Plot Difference says the line too.** The card names the plot
  button, Alt-Shift-P and a Direct Plot; a Plot Difference reads the result by the same load and
  left the same title over the last run (row `P2188-4`, red before). The other way: the three
  doors alone.
- **C6 (issue 2188, Open 2). A Direct Plot, a Plot Difference and Alt-Shift-P say the line for a
  FILE PICKED BY PATH that is gone too**, by the file's name, as Ctrl-R does since issue 2139:
  one question answers every door. The plot button keeps its own line for that state and says no
  second one (rows `P2188-7`). The other way: only a saved result is said at these doors.
- **C7 (issue 2188, Open 3). The line begins `wviewer:` at every door.** It is Ctrl-R's sentence
  word for word ("the same sentence"), and it is the viewer that read. The other way: `ase:` at
  the plot button and the two plots sent from the schematic.

### Open (the user's, NOT built)

- **O1 (issue 2188, Open 4). A short form of the line where the designer looks.** The plot
  button is pressed in the ASE-L window; the line is said in the Command window, which is the
  lowest window at that moment and lies wholly under the schematic window at 1366x768 and at
  1920x1080 (the second reader measured both). What is in view is the title bar and the status
  bar losing the result's name. The card asks for "the same sentence" as Ctrl-R, which is said
  in the Command window alone, so that is what is built. Options: (a) as built; (b) a short
  form over the session's status bar and on the Waveforms window's status row as well, ending
  `see the Command window`, the way a plot that is not made is said since issue 2147
  (`ase::ui::plot_why`), at these doors and at Ctrl-R alike. Recommendation `build` (b), second
  batch (the ruling R4).
- **O2 (issue 2187, Open 5). The engine's right-button box and middle-button pan hand a time
  window to a strip of another result** (older, issue 2141's hand-over; the second reader's
  `p13.tcl`, `box-on-time`, both trees: a box on a time strip writes the box's times onto the
  noise strip beside it). Not built: the hand-over is made in C inside the gesture
  (`graph_shares_x()` names the group by the rect's `sim_type` token and its selection, and no
  Tcl is asked between the gesture and the write); `src/draw.c` and `src/callback.c` are not
  this pass's. Options: (a) as it is; (b) the engine's group test asks what `wviewer::x_with`
  asks of a strip's traces. Recommendation `build` (b), second batch. SMALL PASS, the same
  ground (the second closing reader's F2, `Kv/c2/r1.tcl` part `PANFIRST`): a middle-button
  drag of 60 px to the right as the FIRST gesture on a 100 ns run takes the linear strips to
  `-6.22 .. 93.78 ns` and leaves the `Log X` strip on `0.1 .. 100 ns`; one Ctrl-wheel notch
  later the strips are 392 px apart, 499 px after three; the same on the code before the round.
- **O3 (issue 2188, Open 5). The same sentence where the saved result's own FILE is out of
  reach** (gone, a link to nowhere, unreadable; the folder standing). Older, the same before
  and after: nothing is read, both bars stay right, and four doors say four other lines, two of
  them untrue while a last run and a selection exist (the second reading's F6). Options: (a) as
  it is; (b) `ase::ui::reload_sel_gone` answers for the file too and each door reads the last
  run and says Ctrl-R's sentence with the file's name. Recommendation `build` (b), second batch.
- **O4 (issue 2187, Open 6). A Shift-wheel notch and an arrow key write a line in the session
  log**, so that a session with pans is given again onto its own windows (older, issue 2141's
  Open 5, another item's line; the second reader's `p4.tcl`: 0.015 % away after nine
  gestures). Recommendation `build`, second batch.
- **O5 (issue 2188, Open 6), NEW in the last pass. After a run that FAILS the title names what
  is in view.** Older, the closing reader's F4 (`/home/analog/gbs15/R12/Kv/c1/q7.tcl`): a run
  that ends with exit code 1 while a saved result is selected and drawn takes the result's
  name off the title bar and the status bar, and the saved result's curves stay in the viewer
  until the next door reads the last run; the same with the folder standing or away.
  Options: (a) as it is; (b) the title and the status bar go on naming the saved result while
  its curves are what the viewer holds. Recommendation `build` (b), second batch.
- **O6 (issue 2187, Open 7), NEW in the small pass (ruling M1), together with O2. The `Log X`
  strip when the other strips go left of the data.** By the keys and the wheel here: a
  `Log X` strip that WAS with the pointed strip is left behind when the whole window goes left
  of the run's lowest time, and does not rejoin by itself (row `K2187-18`; `f` shows all). By
  the engine's pan in `src/draw.c`: O2's new measurement. A cure needs a mark of which strip
  was with the pointed one when it lost its place: by the windows alone it cannot be told
  from a strip typed apart (the build that guessed, ruling L3, took a typed window with no
  `u`: the second closing reader's F1, taken out). Options: (a) as it is; (b) the mark, and
  the engine's pan writes `lowest .. upper end` on a log strip. Recommendation `build` (b),
  second batch.

### Look

Both were run off screen in the user's form: the user's start line on a scratch copy of the
workarea inside a copy of their settings (`/home/analog/gbs15/R12/K/reh/start.sh`: the eleventh
round's harness with my copy as the tree), menus invoked, real pointer events, real wheel
buttons and real keys: `### The rehearsal` under `## What I ran`. The four shell lines are the
eleventh round's with the folder renamed; the harness makes the scratch copy, I did not type
them verbatim.

- **L1 (issue 2187).** In a terminal: `cd` to the root of the tree with the change, then
  `rm -rf ~/r12try_wa`
  `mkdir -p ~/r12try_wa && cp -r sky130A ~/r12try_wa/`
  `ln -s "$PWD/src" ~/r12try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r12try_wa/xschem_libs_newsym`
  `cd ~/r12try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r12try_wa/sim`
  If the Tip of the day comes up, press its `Close`. Tools > `Launch ASE-L`; in the ASE-L window
  Session > `Load State`, click `ngspice_state1`, `OK`.
  1. Simulation > `Netlist and Run`. 2. In the Waveforms window: Graph > `Add Graph`; Graph >
  `Add Trace...`, double-click `v(out)`, `OK`; Graph > `Add Graph`; Graph > `Add Trace...`,
  double-click `v(minus)`, `OK`; right-click the X axis of the last strip, `Log X`. 3. Drag with
  the RIGHT button inside the first strip a NARROW box, about a hundredth of the strip's
  width at seven tenths of it (about 1 ns at 70 ns of the 100 ns run): all three strips show
  one span. 4. With the pointer
  inside the first strip, hold Shift and turn the wheel one notch. SEE: the red curve `minus`
  of the first strip and the curve of the last strip are one signal: they still begin at one
  height at the left edge and end at one height at the right edge (between the edges the two
  differ: one axis is logarithmic). Before the change the ends were 0.7 % apart after one
  notch, too little for the eye, and several per cent after ten. 5. Move the pointer into
  the logarithmic strip and press the key Left, then Right: the same. 6. With the pointer in the
  logarithmic strip hold Ctrl and turn the wheel ten notches one way, quickly; WAIT A SECOND;
  then ten the other way, quickly: after each ten the three strips show one span (this is the
  step the eye can judge: before, ten notches left the strips 15 % apart). Notches less than
  half a second apart are one undo step, so without the wait the twenty are one step. 7. Press
  `u` with the pointer on the waveforms: the last ten notches are taken back on every strip at
  once. 8. Press `f` (every strip on its start: the linear ones from 0, the last from 1 ps),
  then with the pointer in the first strip hold Ctrl and turn the wheel one notch in and one
  notch out: the last strip is back on its start (`1 ps .. 100 ns`), not left on the zoomed
  window (the ruling R2). To leave: File > `Quit Xschem` (it asks nothing here).
- **L2 (issue 2188).** The same start. 1. Simulation > `Netlist and Run`. 2. Results >
  `Save…`, type `tranres`, `OK`. 3. Results > `Select…`, click the row `tranres`, `Select` (the
  form says `Selected tranres (tran).`), `Close`; click into the Waveforms window and press
  Ctrl-R: the ASE-L title reads `Analog Sim Environment test_ac — tranres (unsaved)`.
  4. In another terminal: `mv ~/r12try_wa/sim/saved ~/r12try_wa/sim/saved_away`. 5. Press the
  plot button (`~`) of the ASE-L window. SEE: the title bar and the status bar of the ASE-L
  window no longer name `tranres` (`Analog Sim Environment test_ac (unsaved)`, `State:
  (unsaved)`); the Command window ends with `wviewer: the selected result 'tranres' is gone:
  saved is no longer in <your home>/r12try_wa/sim; the last run was read instead:
  test_ac_ase.raw (tran)`, after the bench's own older line about `phout` (before: the last run
  was plotted without a word under a title that went on naming `tranres`). The Command window
  lies under the other windows at that moment: bring it up to read the line (card O1). 6. In
  the terminal: `mv ~/r12try_wa/sim/saved_away ~/r12try_wa/sim/saved`; press the plot button
  again: the title names `tranres` again and nothing is said of a result that is gone.
  7. `mv` the folder away again as in step 4, then Simulation > `Netlist and Run`: when the run
  has ended the title bar and the status bar both read without `tranres` (before the repair
  pass the title bar went on naming it over the new run's curves: the ruling R3). `mv` it back.
  To leave: File > `Quit Xschem` (it asks nothing here).

## What changed that nobody asked for (COMMON 2)

Measured against the tree of before the round. Each is a card above.

- (First pass: strips of two scales that showed different spans before a notch showed one span
  after it. Taken back by the ruling R1: a strip on another span steps by itself as before the
  round; rows `K2187-10` to `K2187-13`.)
- With the pointer on the `Log X` strip the linear strips are handed its window: a Ctrl-wheel
  notch there zooms them about the time under the pointer (before the round about their left
  edge), and after a key right and a key left from the full view they begin at the run's lowest
  positive time, not at zero (issue 2187's Limits; the second reader's point 5).
- A linear window that reaches zero is handed to the `Log X` strip as its lowest positive time
  to the window's upper end (R2); before the round the `Log X` strip moved by its own step.
- After a run that ends with the selected saved result's folder out of reach, the title bar no
  longer names the saved result (R3; older fault, rows `P2188-9`).
- The zoom keys and View > `Zoom In` / `Zoom Out` follow the rule (C3).
- A Plot Difference says the line (C5); a Direct Plot, a Plot Difference and Alt-Shift-P say it
  for a file picked by path that is gone (C6).
- A line `wviewer::zoom_step` of an older session log, given again on strips of two scales, ends
  on one span where that session ended a few per cent apart (issue 2187's Limits).
- Nothing else: strips of one scale, the plain wheel (the Y pan), the keys Up and Down, the Y of
  every strip, Shared X on with the plain strips first, the engine's box, pan and drags, Ctrl-R,
  a finished run's plot and a tab that comes to the front are as they were (rows `K2187-7`,
  `K2187-2`, `K2187-4`, and the family's suites).

## Neighbouring states tried (COMMON 10, 32, 39, 43, 79)

The wheel and the arrow keys (issue 2187):

- A second sub-window in the tab: not moved by a notch in the first (row `K2187-9`); the rule is
  asked of the pointed strip's sub-window alone (row `K2187-A`, two linear strips beside a
  sub-window that holds a logarithmic one).
- A second tab: `wviewer::wheel_zoom` and `wviewer::pan_x` read the layout of the tab shown, as
  before; nothing of a tab that is not shown is written.
- Shared X on with the plain strips first, Shared X on with the first strip of the user's own
  kind, strips of one scale on one window and on different windows, strips of two scales on
  different windows: rows `K2187-7`, `K2187-6`, `K2187-10`.
- A span that reaches time zero (a zoom out on a linear strip): the logarithmic strip stands on
  a finite window, nothing is said (row `K2187-8`).
- Undo: one `u` after a notch, a second `u`, `U`, a burst (row `K2187-5`). With an edit before
  the notch the step is the notch's alone, as before (`wviewer::zoom_step` is untouched; rows of
  `test_wave_zoom_steps_1917` and `test_wave_fit_zoom_undo_1922`, green on three arms).
- The session log on: a Ctrl-wheel notch and an X-only notch are one line each, and given again
  they end on the session's windows (row `K2187-L`, `--logdir`). A pan writes no line, as before.
- No display: the wheel and the keys have no door there; the two pure procs are rows on that arm
  (`K2187-A`).
- A state loaded from an older file, a run under way, a campaign under way: the change reads
  nothing of them (the model's `logx` and `xkindby` of each strip and the `sharedx` flag of the
  tab, as a state stores them since the tenth round); not driven separately.
- In the user's form at 1366x768 and 1920x1080 (the real start line, `test_ac`, a real run,
  real wheel buttons and keys): `### The rehearsal`.

The doors that read (issue 2188):

- The folder moved away; put back; moved with no last run to read either; without rights; a
  file picked by path that is gone: rows `P2188-1` to `P2188-8`.
- A second press of the same door, another door after it, Ctrl-R after it, the last run
  selected by hand: rows `P2188-5` and the `...THE SAME SENTENCE AS CTRL-R` rows.
- No display: no viewer reads, nothing is said, nothing is raised (row `P2188-A`, `--nogui`).
- The Command window closed: the line goes where every line of the viewer goes
  (`wviewer::echo`, unchanged: the call Ctrl-R's line makes); not driven separately.
- A second ASE-L session window on the same bench: the mark and the name are kept per session
  key, as in issue 2139 (its Limits); the other window keeps its own title until its own read.
  Not driven with two windows.
- A campaign under way, Re-run Point under way: the plot doors are refused before their read
  (`ase::ui::viewer_refused`, unchanged), so nothing of this is reached.
- An unsaved edit on the sheet, the autosave file, the undo list of the sheet: no line of the
  change writes a file or touches the sheet; `ase::ui::viewaway_note` repaints the title and the
  status bar's text and raises nothing.

## Time and memory (COMMON 72)

Probe `/home/analog/gbs15/R12/K/pk_probe.tcl` (the fixture's three strips, a private Xvfb, the
events sent as the suites send them; `logs/pk.txt`), on the tree of before the round and on
mine:

| | before | after |
|---|---|---|
| three strips, the third on `Log X`: 20 Shift-wheel notches | 291 ms | 291 ms |
| the same: 20 Ctrl-wheel notches | 292 ms | 305 ms |
| three linear strips: 20 Shift-wheel notches | 291 ms | 307 ms |
| the same: 20 Ctrl-wheel notches | 292 ms | 327 ms |

About 15 ms a notch before and after, most of it the event round of the probe; the differences
are within what two runs of one tree differ by on this shared machine (one run each). The change
adds to a notch one read of the tab's layout and, per strip, a comparison and at most two
logarithms; no call into the engine, no file, no list that grows with the data. The doors of
issue 2188 add one `file exists` walk up the selected result's path per press
(`ase::ui::reload_sel_gone`, as Ctrl-R makes it). Not measured at the user's size (a results
file of many points): nothing of the change reads the data.

## COMMON point 76: what I searched before building

`tests/headless/owed.sh show` (read only) and
`grep -rlE "THE RULING IS STILL THE USER'S|leave .* for me" doc/claude/issues`, then those files
for the wheel, the arrow keys, the selected result, the plot button, a Direct Plot and
Alt-Shift-P. One file answers (issue 2146, a remark on issue 0299: a results file cut in its
data; not this item's subject). Open rule entries near the item: `1781` (should a wheel zoom or
pan leave an automatic axis automatic: what the wheel stores is not changed here: every strip
of the sub-window gets its X written as before, the handed one included), `2143` (the wheel
zoom's check sets its clock by hand: kept, and the new suite sets its own clock the same way),
`2139` (the eleventh round's cards of issue 2139; the user's answer of 2026-12-10 to its Open 1
is this item's second card), `1780` and `1498` (what a plot keeps; the Outputs pane is not
repainted for another result: neither is touched; `ase::ui::sel_away_say` paints the title and
the status bar alone, through `ase::ui::viewaway_note`, as Ctrl-R does). Nothing the user kept
by name is built.

Choices I took that no card and no ruling names: C1 to C7 above, and O1 left unbuilt.

## Gaps I know of

- **No "before" in the user's form.** `Today` was measured by the two suites against the tree
  of before the round (`/home/analog/g11z`, events sent as the suites send them); the rehearsal
  in the user's form was run on my copy alone. The percentages of `## Today` are therefore the
  fixture's, not the user's bench's.
- **States not driven** (`## Neighbouring states tried`): two ASE-L session windows open at once; a state loaded
  from a file of an older version; a run or a campaign under way while the door is pressed; the
  Command window closed (the line goes through `wviewer::echo`, the call Ctrl-R's makes); a
  sub-window whose strips hold results of two analyses with Shared X on beyond row `K2187-6`.
- **A Direct Plot and a Plot Difference read at every press**, so the line is said at every such
  press while the folder is away (seen in the rehearsal; written in issue 2188's `Limits`). The
  plot button and Alt-Shift-P say it once per press as well. Nothing folds repeats.
- **Finding F1 is not repaired** (older, outside the card's words: "Shared X on, as now").
- **The suites a grep found for `dp_finish` and `plot_outputs` that drive the pick mode** were
  not run (list under `## What I ran`): the whole regression is the driver's.
- **The engine's gestures were not touched and not re-measured** beyond the family's suites (the
  box, the middle-button pan, a drag over the X numbers: issue 2141, `graph_x_hand()`).
- **The quiz's display run in the last pass was red once**: the new question's explanation and
  one option were over the budget of row `A9` (434 of 420, 120 of 110 characters). Shortened and
  run again (`logs/f2.verdicts`); the table shows the later run.
- **The user's Windows X server**: nothing here was seen on it (a look is the user's: L1, L2).

## Findings

### F1 LOW, older: under Shared X on, a Ctrl-wheel notch on a strip of the other scale zooms about the left edge

State: a sub-window with Shared X on, the plain (linear) strips first, a strip on `Log X` after
them, the pointer inside the logarithmic strip, one Ctrl-wheel notch. Seen with
`/home/analog/gbs15/R12/K/pk_probe.tcl` (`logs/pk.txt`, the lines `ANCHOR`): the first strip's
left edge does not move and the time under the pointer goes from 0.400 to 0.471 of the plot's
width; the zoom is the FIRST strip's step, and its anchor is taken as if the pointer stood at
that strip's left edge. The same on the tree of before the round (`/home/analog/g11z`) and on
mine: the card says "Shared X on, as now", so the path is not touched. With Shared X off the
same oddity stood before and is gone now (the time under the pointer stays at 0.400).
Nothing is lost and one `u` takes it back. The cure is card C2's other way: one line of
`wviewer::x_step_hands` (drop the test of the first strip's kind), with rows of its own.

## What the driver must decide

1. **Cards C1 to C7 (confirm)**: C4 is rewritten by the ruling R1; the others stand as written.
2. **Cards O1 to O6 (open, NOT built; O5 is new, the closing reader's F4: the title after a
   run that fails; O6 is new, ruling M1: the `Log X` strip when the other strips go left of
   the data, together with O2, which gained a measurement)**, each with the recommendation `build`, second batch: O1
   the short form on the ASE-L status bar; O2 the engine's box and pan beside a strip of
   another result; O3 the sentence where the result's own file is out of reach; O4 the pan's
   line in the session log.
3. **My F1 (LOW, older)** stays with card C2, as ruled.
4. **Look cards L1 and L2**: reworded (the pause, the leave step, a step each for R2 and R3;
   in the last pass L1's step 3 is a NARROW box) and run again as typed at 1366x768; they are
   the user's eyes'.
5. **The reading of "with" in both directions** (`wviewer::x_with`): a strip is with the pointed
   one when a hand-over of EITHER strip's window gives the other's. Needed so that the start of
   a plot counts with the pointer on the `Log X` strip too (the linear strips begin at zero,
   below the logarithmic strip's lowest time). Say if the one-way reading was meant.
6. **The join**: `tests/run_regression.tcl` (every item adds before
   `"headless/test_no_untitled_litter"]` in both lists), `src/startup_quiz_bank.tcl` (my two
   entries follow `wv-zoom-on-log-strip-other-strips`, whose `why` and proof I changed; two
   topics gain one question each), the stamps of issues 2139 and 2141 (`open=` counts), one
   proc of `src/ase.tcl` (`ase::result_view_reset`), and since the last pass one list of
   `tests/headless/test_wave_grid.tcl` (`gzr_borrow`, beside item N1's hunks): `## Join`.

## About my own runs

- No `kill`, `pkill` or `killall`, no signal to any process. No run of mine met its `timeout`;
  no form or box was left open (each probe closes its own by a poll and ends by its own quit).
- One process tree at a time. Three queues ran in the background, each started after the one
  before had ended, each start inside them behind the guard: `p1` (the whole list on the three
  arms), `f1` (after the last edit) and `g1` (the display runs of `p1` that came before that
  edit, again). `f2` (the quiz again after its texts were shortened) and `f3` (the stamp fence
  again) ran in the foreground between them.
  The guard made two starts of `f1` wait (180 s and 60 s: another session's whole regression
  was running); the waits are not counted in my time. The two rehearsals of the look cards
  ran in the foreground after `f1` had ended, one after the other.
- xschem was started only through `tests/headless/run_suites.sh`, `tests/headless/gated_xschem.sh`
  and the rehearsal harness, each on a private Xvfb with `DISPLAY` unset first; never on the
  user's screen. The simulator of the rehearsal is `/home/analog/gbs15/R9/simbin/ngspice` by its
  full path (the harness's link in the throwaway home); `ngspice` of the PATH was never started.
- The "before" runs used the built binary of `/home/analog/g11z` through `XSCHEM=` with MY
  copy's suites and fixtures; nothing was written in that tree (`git status --short` there is
  empty after them).
- Nothing was committed; no `git stash`, `reset` or `checkout`. Written: my copy
  `/home/analog/g12k` and `/home/analog/gbs15/R12/K/` alone. The throwaway homes of the
  rehearsals and the launchers' scratch folders are removed.
- The full regression was not run (the driver's).
- Time: started at 07:55:41, this receipt filled at 08:54:08 (both by `date`), of 130 minutes; the guard
  waited 240 s in all (180 s and 60 s in `f1`).
- Every clock time in this receipt and in the logs comes from `date`.

## `git status --short` of my copy

At 08:54:08 (by `date`), HEAD `5482231da` (the round's base; nothing committed):

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/2139-ctrl-r-says-that-the-selected-result-is-gone-and-the-title-follows-what-is-in-view.md
 M doc/claude/issues/2141-waveform-viewer-a-zoom-or-a-pan-on-one-strip-hands-its-x-window-to-the-others-in-their-own-scale.md
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2187-waveform-viewer-a-wheel-notch-or-an-arrow-key-on-two-scales-steps-the-pointed-strip-and-hands-its-window-to-the-others.md
?? doc/claude/issues/2188-with-the-selected-saved-result-out-of-reach-the-plot-button-alt-shift-p-and-a-direct-plot-say-so-and-the-title-follows.md
?? doc/claude/left_1915_batch/receipts/R12-K-fix.md
?? tests/headless/test_plot_selected_gone_2188.tcl
?? tests/headless/test_wave_wheel_two_scales_2187.tcl
```

`git -C /home/analog/g11z status --short` prints 0 lines.

## Repair pass (rulings12_K1)

Started 10:34:57 by `date`, limit 80 minutes. The second reader's report
(`/home/analog/gbs15/driver/verify12_K1.md`, probes in `/home/analog/gbs15/R12/Kv/`, read and
copied, nothing written there) and the driver's rulings
(`/home/analog/gbs15/R12/rulings12_K1.md`). Written: `/home/analog/g12k` and
`/home/analog/gbs15/R12/K/` alone; nothing committed; `src/draw.c` and `src/callback.c`
untouched.

### Built, per ruling

- **R1 (the reader's F1, F4, F5): ONE rule, built.** Before a step `wviewer::wheel_zoom` and
  `wviewer::pan_x` ask `wviewer::x_withs` which strips of the sub-window are WITH the pointed
  strip: those whose window is what a hand-over of the pointed strip's gives, or whose
  hand-over gives the pointed strip's (`wviewer::x_with`, by `wviewer::x_handed` and
  `wviewer::x_one_window`). Those are handed the pointed strip's new window, as built; every
  other strip takes the step it took before the round (the old line of each arm, untouched).
  **The tolerance has a name, `wviewer::x_with_tol`: a millionth of the wider of the two
  windows, in the unit the strip stores; row `K2187-A THE TOLERANCE OF WITH IS NAMED AND HELD`
  holds it** (a ten-millionth apart is one window, a hundred-thousandth apart is two).
  **The belt for F1 is one helper**, `wviewer::strip_results` (the results a strip's traces
  name, by `wviewer::db_suffix`), asked inside `wviewer::x_with`: two strips that both show
  curves, of different results, are never with each other, whatever their windows. A strip
  with no trace is judged by its window alone, so after a box an empty strip still follows
  (the reader measured that as harmless).
  **The engine's box and pan: NOT built, card O2.** They cannot ask this helper without a
  change in C: `graph_shares_x()` (`src/draw.c`) names the group by the rect's `sim_type`
  token and its selection, and the hand-over is written inside the gesture with no Tcl
  between. The one Tcl road would be a `sim_type` token on the strip's rect, which the engine
  also reads when it draws the strip; that it leaves the drawing as it is I did not show, so
  it is not taken.
- **R2 (F3): built.** `wviewer::x_handed` takes the lowest positive X of the target strip's
  result (`wviewer::x_low`): a LINEAR strip's window whose lower end is at or below it (zero,
  below zero, the dust `1e-25`) is handed to a LOGARITHMIC strip as that lowest X to the
  window's upper end; a window that ends at or below it has no place, as before; powers
  between two logarithmic strips pass as they are. `wviewer::x_low` reads the engine's loaded
  data (`wviewer::db_xrange`, the proc issue 2073 reads a result's range with) once per file
  as it stands on disk (name, analysis, time, size) and keeps the answer. The start of a plot
  counts as "with" (row `K2187-A WHICH STRIPS ARE WITH THE POINTED ONE`, and by real events
  the two last rows of `K2187-14`).
- **R3 (F2, older): built.** `ase::result_view_reset` (`src/ase.tcl`) repaints also when the
  window last painted a saved result (`ase::ui::viewpainted`, the record
  `ase::ui::result_view_changed` keeps and `ase::ui::result_view_sync` reads). The pick goes
  back to the last run as at every run; the only line said is the one every run says when the
  view goes back to the last run; nothing about a result that is gone.
- **R4: cards and papers, nothing built.** Issue 2188: a Limits line and Open 5 for F6 (card
  O3). Issue 2187: Limits for F1 (the engine's box, Open 5, card O2), F3 as it is after R2,
  F5, the linear strips handed the `Log X` strip's window; Open 4 rewritten (card C4); Open 6
  for F10 (card O4). Issue 2141: Open 3 no longer opens "DEFECT, older, not built". Stamps:
  2187 `open=6`, 2188 `open=5`. Look cards L1 and L2 reworded (the pause between the two tens,
  the leave step that is true, a step each for R2 and R3) and run again as typed at 1366x768.
  The receipt's `## Join` no longer names G as a changer of `src/ase_window.tcl`. Quiz: three
  entries reworded inside their budgets, two proofs follow the new code.

### The new rows and how each was seen red

Red on the copy as it stood before the pass: the two source files of before the pass
(`/home/analog/gbs15/R12/K/pre/`) put in place for ONE run of the two suites on the display
arm, then the repaired files put back and compared byte for byte (`cmp`)
(`logs/red2.verdicts`: 2187 `30 FAILED (50 passed)`, 2188 `6 FAILED (39 passed)`).

| rows | by | red before the pass |
|---|---|---|
| `K2187-A`, four new rows (both arms): the lowest point in `wviewer::x_handed`; the tolerance; which strips are with; a strip of another result | the pure procs | 4 (the procs are not there) |
| `K2187-8` (rewritten): ten Ctrl-wheel notches out past zero: the `Log X` strip from the run's lowest time to the linear strips' upper end | real wheel events | 1 |
| `K2187-10` (rewritten): a strip on another span moves by its own twentieth | real wheel events | 1 (it was put on the pointed span) |
| `K2187-11` (the reader's `p13.tcl`, `p14.tcl`): a noise result beside two time strips; Shift-wheel, key Right, Ctrl-wheel, `Z` on a time strip; Shift-wheel, key Left, Ctrl-wheel on the noise strip | real wheel and key events | 7 of 7 |
| `K2187-12` (the reader's `p3.tcl`, its six lines): a window typed in the real `Axes...` form | real events, `u` | 4 of 6; the two one-scale lines green before and after, on purpose |
| `K2187-13` (the reader's `p11.tcl`, `p12.tcl`): the pointer over an empty strip, four gestures; the pointer on a curve strip | real events | 5 of 5 |
| `K2187-14` (the reader's `p8.tcl`): twelve round trips from the full view; the start of a plot counts | real events, View menu invoked | 8 of 14; green before and after, on purpose: `key-Left-Right`, `ctrl-out-in`, the two trips on the `Log X` strip, the two "counts as with" rows |
| `P2188-9` (the reader's `p6.tcl`, door `run`): ways `standing`, `savedmoved`, `dirmoved`, `dir000` | the fixture's finished run (`rw_finished`, which calls `ase::ui::run_finished`); the plot button after it | 6 of 8; `standing` green before and after, on purpose |

`K2187-15` (added in the pass, for my own F3 below): the lowest positive time that is kept is
the loaded data's, also when a run rewrites the file before the viewer reads it. Seen red on
the first cut of `wviewer::x_low` (the file of 10:47 put in place for one run of the suite,
`logs/red3.verdicts`, then the final file put back and compared): `2 FAILED (80 passed)`: `K2187-15` gave `{2.5e-10 2.5e-10 2.5e-10}` (the old run's lowest time after the new run was read), and the tolerance row of `K2187-A`, red there only because that file still carried the proc under its first name (F2).

### Findings of the pass (mine)

### F2 MEDIUM, made in the pass and repaired in it: a new proc took the name of an older one

My first name for `wviewer::x_one_window` was `wviewer::x_same`, which `src/wave_viewer.tcl`
already holds (the test of two X columns, five callers). The second definition replaced the
first for eleven minutes of the pass (10:41 to 10:52). My two suites were green on it; the
family was not: `test_wave_zoom_steps_1917` `1 FAILED`, `test_wave_fit_zoom_undo_1922`
`9 FAILED`, `test_wave_subwindows` `9 FAILED` in queue `v1`. Renamed at 10:52:31; the older
proc compared byte for byte with the file of before the pass; every suite that had started
before the last edit of the file was run again (queue `v2`). Then every proc name of both
passes was counted in the tree of before the round and in eleven neighbours' copies: 0
definitions each. A join must still grep a new name before taking it: the note of the
driver's about `menu` holds for a namespace's own procs too.

### F3 LOW, made in the pass and repaired in it: the kept lowest X could outlive its data

`wviewer::x_low` first kept its answer per file on disk alone. A run rewrites the file before
the viewer reads it again; a notch in that moment kept the OLD data's lowest X under the NEW
file's stamp. Now the stamp also holds what the engine has of the result in view (its number
of points, its first two X values). Row `K2187-15`. For a result that is NOT the one in view
(a strip of another result) the stamp is the disk's alone: such a strip is handed no window
by this rule (the belt), so its lowest X is asked only for the two-way test of "with" between
two strips of that same other result.

### F4 LOW, a probe's: a key helper that takes the keyboard after moving the pointer

My first cut of the suite's `k_g` sent its `<Motion>` and then took the keyboard (`ms_focus`),
which moves the pointer: the first key of a row went to the first strip. One row was red for
it (`on-the-LOG-strip-key-Right-Left`) and one green for the wrong reason (`K2187-13`, the key
Right over the empty strip). Seen with `k2_probe.tcl`; the helper now takes the keyboard
first. Lesson in `doc/claude/TEST_LESSONS.md`, section 1.

### What was left out, and why

- **The engine's box and pan beside a strip of another result** (card O2): a change in C.
  Seen on the way: in that state the two time strips, left automatic, already show
  `0 .. 1e5` right after the noise strip is made (the engine's full view takes the noise
  strip's frequencies into the time strips' group; both trees, the reader's `p13` start
  lines). The same cause; it is why the reader, and row `K2187-11`, type the time strips onto
  `1 ns .. 9 ns` first.
- **F6, F10, O1**: open cards by the ruling R4 (O3, O4, O1); nothing built.
- **A strip left behind** (a window that ends at or below the lowest time; powers no number
  holds) is from then on not with the pointed strip and steps by itself until a box, a pan or
  Fit; first pass: it joined again at the first notch that had a place. Issue 2187's first
  Limit says so. Not driven by a row.
- **With the pointer on the `Log X` strip the linear strips are handed its window**, which
  begins at the lowest positive time, not at zero (issue 2187's Limits; the reader's table
  showed it and did not call it a fault). Not changed.
- **A strip that holds traces of two results** steps by itself. Not driven.
- **Not driven in this pass**: an AC result beside the transient (the same belt as the noise
  result; row `S2073-5`'s door); F1's state made through the forms a hand uses; two ASE-L
  windows; a state loaded from an older file; `wviewer::x_low` for a file that is gone from
  the disk (nothing is kept then: every notch reads the data) and at sizes above 200001
  points.
- **The reading of "with" both ways** is mine (decision 5 above).

### Time (COMMON 72), `/home/analog/gbs15/R12/K/pk2_probe.tcl`, `logs/pk2.txt`

One run on my copy after the pass, the machine shared with other sessions' runs (the three
linear strips, a path the pass did not touch, read 466 and 506 ms where the first pass read
307 and 327 ms: the figures of two runs are not one scale):

| | after the pass |
|---|---|
| three strips, the third on `Log X`: 20 Shift-wheel notches | 541 ms |
| the same: 20 Ctrl-wheel notches | 501 ms |
| three linear strips (the rule is not asked): 20 Shift-wheel notches | 466 ms |
| the same: 20 Ctrl-wheel notches | 506 ms |
| `wviewer::x_low` on a transient of 200001 points: the first ask | 232 ms |
| the same: the next ask | 0.18 ms |
| that file on two strips (the second on `Log X`): 20 Shift-wheel notches | 578 ms |

What the pass adds to a notch on two scales: the window of each strip read back once more
(`wviewer::graph_range`), one `xschem raw info` and two `file` stats per strip, a few
comparisons: within what two runs differ by here (541 against 466 ms for 20 notches at the
worst reading: under 4 ms a notch). **The first notch on two scales after a load walks the X
column once in Tcl** (`wviewer::db_xrange`): 232 ms for 200001 points, about 1.2 us a point,
so about 2.3 s at that ONE notch for a result of two million points; every later notch on
that data is 0.2 ms. Not measured above 200001 points. A cheaper road exists only in C (the
engine keeps that number while it fits a logarithmic view): not this pass's. Memory: one list
of the X column while it is walked, freed after; one kept number per results file.

### Look cards as typed, at 1366x768 (`reh/sc/L1.tcl`, `L2.tcl`; the reader's `L1y.tcl`, `L2y.tcl` copied with my folder's paths)

Each from a fresh start through `reh/start.sh` (the user's start line on a scratch copy of the
workarea in a copy of their settings, a real run, real wheel buttons and keys), each `exit=0`
with no `PROBE-ERR` line; logs `reh/logs/L1_r.txt`, `L2_r.txt`, `L1y_r.txt`, `L2y_r.txt`.

- **L1 as typed** (80 lines): the box, the Shift-wheel notch, the keys Left and Right on the
  logarithmic strip: `EVERY STRIP ON ONE SPAN=1` at each reading. Ten Ctrl-wheel notches in,
  A SECOND'S WAIT, ten out: undo depth 5 then 6; `u`: depth 5, every strip on the zoomed
  window again (the last ten taken back). New step 8: `f`: the linear strips `0 .. 100 ns`,
  the last strip `1 ps .. 100 ns`; one Ctrl-wheel notch in on the first strip: all three on
  `8.71 .. 88.7 ns`; one notch out: the linear strips `0 .. 100 ns` and **the last strip back
  on `1 ps .. 100 ns`** (before the pass it stayed on `8.71 .. 88.7 ns`: the reader's F3).
- **The reader's `L1y`** (73 lines), the same steps as their report: after the notch in and
  out, after key Right and key Left, after three Shift-wheel notches right and three left
  (the linear strips on their own dust `-8.3e-25 s .. 100 ns`, as before the round): the last
  strip on `1 ps .. 100 ns` each time.
- **L2 as typed** (41 lines): the title with `tranres`; the folder moved; the plot button: the
  line, the title bar `Analog Sim Environment test_ac (unsaved)`, the status bar `State:
  (unsaved)`; the folder back, the plot button: `... — tranres (unsaved)` again. New step 7:
  the folder moved again, Simulation > `Netlist and Run` (a real run): the title bar reads
  `Analog Sim Environment test_ac (unsaved)`, the status bar `State: (unsaved)`.
- **The reader's `L2y`** (39 lines), a real run as the FIRST door after the folder went away:
  the title bar `Analog Sim Environment test_ac (unsaved)` (their report: `— tranres` on both
  trees), the selection the last run; Ctrl-R and the plot button after it leave it so.
- File > `Quit Xschem` ended xschem with no box in all four (the leave step as the cards now
  say it). The start line writes the product's default session log: three files
  `/tmp/Xschem.log.<n>` were mine (each names my folder) and are removed.
  The first pass's rehearsals wrote such files as well, which I had not seen then (the first
  pass's `## About my own runs` does not say it); none that names my folder stands in `/tmp`
  now (`ls /tmp/Xschem.log.*` after the removal: nothing).

### Runs of the pass

One process tree at a time, each start behind the guard at `nice -n 15 ionice -c 3`, on a
private Xvfb; no `kill`, no signal; no run met its `timeout`. Queues: `r1`, `r2` (the two
suites while building), `red2` (the copy as it stood), `v1` (the whole list; its runs before
the last edit of `src/wave_viewer.tcl` at 10:56:07 are superseded), `v2` (those again),
`red3`. The guard waited never (no wait line in any queue of the pass). The cells below are the LAST run of each suite on each
arm, all after the last edit of the code; `1366x768` is the display arm with
`AUDIT_SCREEN=1366x768x24`.

| suite | `--nogui` | the display | `--logdir` | 1366x768 |
|---|---|---|---|---|
| `test_wave_wheel_two_scales_2187` | 10 | 82 | 83 | 82 |
| `test_plot_selected_gone_2188` | 5 | 45 | 45 | 45 |
| `test_wave_log_strip_own_x_2073` | 5 | 14 |  |  |
| `test_wave_zoom_other_scale_2141` | 10 | 72 |  |  |
| `test_reload_selected_gone_2139` | 14 | 41 |  |  |
| `test_wave_axes_form_strip_2142` |  | 64 |  |  |
| `test_wave_wheel_axis_1910` |  | 137 |  |  |
| `test_wave_sharedx_user_strip_2082` |  | 34 |  |  |
| `test_wave_axis_zoom` |  | 374 |  |  |
| `test_wave_zoom_steps_1917` |  | 125 |  |  |
| `test_wave_fit_zoom_undo_1922` |  | 161 |  |  |
| `test_wave_subwindows` |  | 610 |  |  |
| `test_wave_viewer` |  | 535 |  |  |
| `test_ase_saved_results_1705` |  | 92 |  |  |
| `test_replace_plot_step_2140` |  | 21 |  |  |
| `test_ase_cosim` | 342 | 342 |  |  |
| `test_ase_current_repair` | 51 | 54 |  |  |
| `test_ase_log_seam_0207` | skips itself | 49 |  |  |
| `test_ase_param_row_handover_2074` | 8 | 19 |  |  |
| `test_ase_persist` | 64 | 172 |  |  |
| `test_ase_plot` | 31 | 161 |  |  |
| `test_ase_plot_row_cure_2023` | 12 | 32 |  |  |
| `test_ase_terminal_pick_1724` | 272 | 272 |  |  |
| `test_ase_window` | 72 | 392 |  |  |
| `test_cmdmode_descend_0201` | skips itself | 130 |  |  |
| `test_noise_run_plots_2147` | 64 | 88 |  |  |
| `test_phase_rows_plot_1986` | 189 | 189 |  |  |
| `test_pin_marker_1724` | 81 | 151 |  |  |
| `test_run_keyboard_stays_2121` | 5 | 32 |  |  |
| `test_select_label_text_1904` | skips itself | 12 |  |  |
| `test_sod_colours_1906` | skips itself | 47 |  |  |
| `test_sod_pick_no_select_0204` | skips itself | 75 |  |  |
| `test_sod_rect_1902` | skips itself | 52 |  |  |
| `test_sod_rect_toggle_1907` | 23 | 36 |  |  |
| `test_sod_take_back_1903` | skips itself | 35 |  |  |
| `test_wave_ac_axes` | 54 | 67 |  |  |
| `test_wave_clear_all` | 3 | 76 |  |  |
| `test_wave_crossdb_trace` | 56 | 130 |  |  |
| `test_wave_modes` | 212 | 489 |  |  |
| `test_wave_noise_log_x_2024` | 11 | 26 |  |  |
| `test_startup_quiz` | 641 | 726 | 726 |  |
| `test_issue_stamp` | 102 | 102 | 102 |  |
| `test_registered_banner_1626` | 10 |  |  |  |
| `test_no_untitled_litter` | 21 |  |  |  |

44 suites. Cells that are not a count of passed checks, `PASS` (a banner with no count) or `skips itself` (the suite prints `needs Tk/X` on `--nogui`): 0.

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `info complete` of the
seven Tcl files I changed (four of `src/` and `tests/`, `tests/run_regression.tcl`, the two suites): 1 each. `git status --short` of my copy at 11:11:00 by `date`:

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/2139-ctrl-r-says-that-the-selected-result-is-gone-and-the-title-follows-what-is-in-view.md
 M doc/claude/issues/2141-waveform-viewer-a-zoom-or-a-pan-on-one-strip-hands-its-x-window-to-the-others-in-their-own-scale.md
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2187-waveform-viewer-a-wheel-notch-or-an-arrow-key-on-two-scales-steps-the-pointed-strip-and-hands-its-window-to-the-others.md
?? doc/claude/issues/2188-with-the-selected-saved-result-out-of-reach-the-plot-button-alt-shift-p-and-a-direct-plot-say-so-and-the-title-follows.md
?? doc/claude/left_1915_batch/receipts/R12-K-fix.md
?? tests/headless/test_plot_selected_gone_2188.tcl
?? tests/headless/test_wave_wheel_two_scales_2187.tcl
```

`/home/analog/g11z` (the tree of before the round, read only for me): `git status --short`
there now lists two untracked files, `plot.pdf` and `plot.svg`, of 11:03 today. No start of
mine in this pass had that tree as its folder or its binary (the red runs of the pass swapped
files inside my own copy; the first pass's "before" runs were made from my copy's root and
left that tree's status empty); they are another session's and stand as found.

The pass ended at 11:11:57 by `date` (started 10:34:57; the limit was 80 minutes). Kept in
`/home/analog/gbs15/R12/K/`: `pre/` (the source files of before the pass), `post/` (the first
cut of the pass, for `red3`), `final/` (the files the last runs saw, equal to the copy's by
`cmp`), the probes `k2_probe.tcl` and `pk2_probe.tcl`, the queues `runrep.sh` and
`runrep2.sh`, the logs.

## Last pass (rulings12_Kc)

Started 11:46:46 by `date` (limit 60 minutes); this section was written at 12:06:13. The driver's
last rulings (`/home/analog/gbs15/R12/rulings12_Kc.md`, L1 to L6) on the closing reader's report
(`/home/analog/gbs15/driver/verify12_Kc.md`, probes in `/home/analog/gbs15/R12/Kv/c1/`: read and
copied, never written). Changed in the pass: my own procs of `src/wave_viewer.tcl` (125 lines
in, 26 out against the copy as it stood, kept in `/home/analog/gbs15/R12/K/pre3/`), the suite
`tests/headless/test_wave_wheel_two_scales_2187.tcl`, one list of
`tests/headless/test_wave_grid.tcl` (a fence that names every proc that borrows a database:
below), issues 2187 and 2188, one bullet of `doc/claude/TEST_LESSONS.md`, this receipt. NOT
touched: `src/ase.tcl` (R3 stands as built), `src/ase_window.tcl`, the quiz bank, the 2188
suite, `wviewer::wheel_zoom`, `wviewer::pan_x`, `src/callback.c`, `src/draw.c`. Nothing committed.

### Built, per ruling

- **L1 (F1 HIGH, made by the repair pass): "with" holds against the engine's eight written
  figures.** `wviewer::x_one_window` now allows each end the LARGER of two things: a millionth
  of the wider window (`wviewer::x_with_tol`, as built: for windows Tcl wrote) and
  `wviewer::x_end_tol` of the compared strip's own end. **The figure is
  `wviewer::x_with_figs` = 2e-7 of the number.** Why: a number written with eight figures is
  off by at most half a unit of its eighth figure, which is at most 5e-8 of itself; the two
  strips' ends are each rounded on their own, so twice that; and as much again for margin. It
  is taken in the unit the compared strip stores: on a `Log X` strip a power `p`,
  `2e-7 * (|p| + 1)` (the one, so that a power near zero keeps a tolerance); on a linear strip
  beside a linear strip `2e-7 * |x|`; on a linear strip whose window is compared with one
  handed from powers `2e-7 * |x| * (ln 10 * |log10 |x|| + 1)` (the power's rounding carried to
  the value). Kept, each by a row that stayed green: the typed window of the first reader's
  `p3.tcl` stays apart (rows `K2187-12`), the noise strip's belt (`wviewer::strip_results`, rows
  `K2187-11`, `K2187-A ...A STRIP OF ANOTHER RESULT`), the inside/outside pair of
  `K2187-A THE TOLERANCE` (reworded: a ten-millionth of the window apart is one window, a
  hundred-thousandth apart is two, on a window the eight figures do not reach). The table of
  the reader's `withprob.py` with the new tolerance is below.
- **L2 (F2 MEDIUM): only an end with no place on a log scale is replaced.**
  `wviewer::x_handed`, for a `Log X` strip handed a linear window: a lower end that is zero,
  below zero, or closer to zero than a billionth of the window's width
  (`wviewer::x_no_log_place`, new) becomes the result's lowest positive X; EVERY OTHER lower
  end is handed as it is, also one below the lowest X. Rows `K2187-17` (the reader's `q6.tcl`
  by real keys: a noise result of 1 kHz to 100 kHz, keys Left on its linear strip, both strips
  on `500 Hz .. 10.5 kHz` at the fifth key, Shared X off and on), `K2187-A ONLY AN END WITH NO
  PLACE ON A LOG SCALE IS REPLACED` (pure: an end at zero, below zero, at dust on either side
  of zero: replaced; an end between zero and the lowest point, an end above it, a whole window
  below the lowest point: handed as they are; a window with no place that ends at or below
  the lowest point: nothing handed). The first reader's `p8` table (rows
  `K2187-14`: every round trip from the full view ends with the `Log X` strip on its start) is
  green as before. The reader's `q5.tcl` part AC: see `### What was left out`.
- **L3 (F5 LOW): BUILT, seven lines.** While the pointed linear window has no place at all on
  the log scale (its lower end has none and its upper end is at or below the lowest positive
  X), `wviewer::x_handed` hands nothing (one line: the `Log X` strip is left as it is) and
  `wviewer::x_with` still answers "with" (six lines), so the first step that brings the window
  back over the data hands it again. Row `K2187-18` (the reader's `q3.tcl` part c by real
  keys: every strip on `0.3 .. 0.5 ns`, the run's lowest time 0.25 ns, thirty keys Left and
  thirty Right: every strip back on its window to eight figures). The other end (forty
  notches out on the `Log X` strip pass the powers a number holds) stays a Limit of issue
  2187, as ruled.
- **L4 (F7 LOW): the lowest positive X is found from the front.** `wviewer::db_xlow` (new):
  per data set, where the X ascends by its first and last value, the first value above zero
  is found by halving (`xschem raw value`, full figures); only a data set that does not ascend
  is walked (`xschem raw values`). `wviewer::x_low` asks it and keeps the answer as before.
  Row `K2187-19`: the answer equals the walk's (`wviewer::db_xrange`) on five fixtures: an
  ascending one from zero, an ascending one from below zero, a descending one, a stepped one
  (three data sets, the last descending), one whose X never rises above zero (no answer from
  either). The times are below.
- **L5: measured, nothing to build, no card.** One `u` after a Ctrl-wheel notch that handed
  its window brings back EVERY strip's window of before the notch, the handed ones too (the
  windows are the same text as before the notch): row `K2187-20`, green before the pass and
  after it. Its second row says what a key does: a pan is no undo step (issue 1917), for the
  pointed strip and the handed ones alike; issue 2187 says both in one line.
- **L6: papers and cards, nothing built.** Issue 2187: the sentence of "with", L2's and L3's
  words in "From the full view" and in the first Limit, and four Limits lines: F3 (a window
  typed `-5n .. 10n` at the full view is handed the `Log X` strip's window when the pointer is
  on that strip; `f` or Graph > `Axes...` gives it back), (b) (`f` gives zero back; a round
  trip on a linear strip afterwards does not), (d) (the kept lowest X is the loaded data's
  until the viewer reads the file again; one kept entry per file and analysis), the powers no
  number holds. Issue 2188: one Limits line and Open 6 for F4 (stamp `open=6`). Cards: C4 with
  L1's words; O1 to O4 as they were; **O5 new** (F4, OPEN, `build`, second batch); look L1's
  step 3 is a NARROW box. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

### The rows and how each was seen red

The copy as it stood before the pass (`/home/analog/gbs15/R12/K/pre3/wave_viewer.tcl`) was put
in place for ONE run of the new suite on a private display (`logs/red4.*`), then the final
file was put back and compared byte for byte (`cmp` against `/home/analog/gbs15/R12/K/final/`):
**`26 FAILED (85 passed)`**:

| rows | red on the copy as it stood | why |
|---|---|---|
| `K2187-16` a narrow right-button box (0.90 to 0.92 and 0.70 to 0.71 of the first strip), then one and three steps of Ctrl-wheel, Shift-wheel, key Left, key Right, the pointer on the first strip and on the `Log X` strip | 16 of 16 | the `Log X` strip was not with: it stepped by itself |
| `K2187-16` THE SECOND ROAD (the reader's `q8.tcl`: a box, ten Ctrl-wheel notches in, a middle-button drag of 60 px and of -200 px, one more notch, three Shift-wheel notches) | 2 of 2 | the same after the engine's pan |
| `K2187-17` the noise result, keys Left, Shared X off and on | 2 of 2 | the fifth key read `1 kHz .. 10.5 kHz` |
| `K2187-18` thirty keys Left and thirty Right | 1 of 1 | the `Log X` strip stayed behind for good |
| `K2187-20` a key Right that handed its window, then `u` | 1 of 2 | after the narrow box the strips were not with; the `u` row itself was green (L5 is a measurement) |
| `K2187-A` the three reworded or new rows (the end with no place, the tolerance, the engine's eight figures and the strip that waits) | 3 of 3 | |
| `K2187-19` the front read | the group stopped at its first call | `wviewer::db_xlow` did not exist |

One fault of my own probe on the way (`logs/c1.*`, `1 FAILED (111 passed)` on the final code):
`K2187-19` compared the front read (full figures) with the walk (sixteen figures) by `==` on
a fixture that starts below zero; the row now allows `1e-14` of the value and says so.

### The tolerance against what the engine writes (the reader's `withprob.py`, copied as `/home/analog/gbs15/R12/K/withprob2.py` with the new tolerance; `logs/withprob2.txt`)

Per run length and box width, 100000 boxes at random places: each strip's window written with
eight figures on its own (the linear strips' values, the `Log X` strip's powers), then the
question `wviewer::x_with` asks, as it stood and as it is.

| run | box width as a share of the run | boxes after which the Log X strip is WITH: as it stood | now (either way) | now (both ways) |
|---|---|---|---|---|
| 100 ns | 50 % | 100 % | 100 % | 100 % |
| 100 ns | 10 % | 99 % | 100 % | 100 % |
| 100 ns | 5 % | 54 % | 100 % | 100 % |
| 100 ns | 2 % | 9 % | 100 % | 100 % |
| 100 ns | 1 % | 2 % | 100 % | 100 % |
| 100 ns | 0.2 % | 0 % | 100 % | 100 % |
| 100 ns | 0.1 % | 0 % | 100 % | 100 % |
| 10 us | 50 % | 100 % | 100 % | 100 % |
| 10 us | 10 % | 99 % | 100 % | 100 % |
| 10 us | 5 % | 54 % | 100 % | 100 % |
| 10 us | 2 % | 10 % | 100 % | 100 % |
| 10 us | 1 % | 2 % | 100 % | 100 % |
| 10 us | 0.2 % | 0 % | 100 % | 100 % |
| 10 us | 0.1 % | 0 % | 100 % | 100 % |
| 1 ms | 50 % | 100 % | 100 % | 100 % |
| 1 ms | 10 % | 99 % | 100 % | 100 % |
| 1 ms | 5 % | 56 % | 100 % | 100 % |
| 1 ms | 2 % | 9 % | 100 % | 100 % |
| 1 ms | 1 % | 3 % | 100 % | 100 % |
| 1 ms | 0.2 % | 0 % | 100 % | 100 % |
| 1 ms | 0.1 % | 0 % | 100 % | 100 % |
| 50 ps | 50 % | 64 % | 100 % | 100 % |
| 50 ps | 10 % | 3 % | 100 % | 100 % |
| 50 ps | 5 % | 1 % | 100 % | 100 % |
| 50 ps | 2 % | 0 % | 100 % | 100 % |
| 50 ps | 1 % | 0 % | 100 % | 100 % |
| 50 ps | 0.2 % | 0 % | 100 % | 100 % |
| 50 ps | 0.1 % | 0 % | 100 % | 100 % |
| 2 s | 50 % | 100 % | 100 % | 100 % |
| 2 s | 10 % | 100 % | 100 % | 100 % |
| 2 s | 5 % | 100 % | 100 % | 100 % |
| 2 s | 2 % | 79 % | 100 % | 100 % |
| 2 s | 1 % | 49 % | 100 % | 100 % |
| 2 s | 0.2 % | 17 % | 100 % | 100 % |
| 2 s | 0.1 % | 6 % | 100 % | 100 % |
worst difference of an end as a share of what the eight-figure tolerance allows (100000 boxes): 0.24

The boxes go down to a thousandth of the run and the 50 ps run puts every time under 100 ps.

### Time: the lowest positive X of 2,000,001 points (`/home/analog/gbs15/R12/K/pk3_probe.tcl`, `logs/pk3.txt`; not a row)

A raw file of 2,000,001 points whose time ascends (48 MB, written by the probe into my
folder), on a private display, the machine shared:

| what | before the pass (the walk, `wviewer::db_xrange`) | after (from the front, `wviewer::db_xlow`) |
|---|---|---|
| the lowest positive X of the file, the proc itself | 2161 ms | 0.76 ms |
| `wviewer::x_low`, the first ask after the load | (the walk: the closing reader measured 1771 ms) | 0.74 ms |
| `wviewer::x_low`, the next ask (kept) | 0.64 ms (the reader's figure) | 0.23 ms |

Both give the same value (5e-15 here). The first three Shift-wheel notches after the load on
one linear and one `Log X` strip took 240, 225 and 214 ms: the notch's own redraw of two
million points, with no walk in the first of them any more.

### Look L1 as typed, at 1366x768, with a NARROW drag (`reh/sc/L1.tcl`, `reh/logs/L1_n.txt`)

The card's steps typed by the harness in the user's form (the user's start line on a scratch
copy of the workarea, menus invoked, real pointer events, wheel buttons and keys), exit 0, 80
lines:

- STEP 3, the right-button drag from x=478 to x=484 of the first strip (six pixels, 62 to 146
  down): every strip on `69.058 ns .. 70.175 ns` (1.1 ns wide at 70 ns of the 100 ns run),
  `EVERY STRIP ON ONE SPAN=1`.
- STEP 4, one Shift-wheel notch on the first strip: every strip on `69.114 ns .. 70.231 ns`,
  one span (the `Log X` strip stores `-7.16 .. -7.153`).
- STEP 5, the keys Left and Right with the pointer in the `Log X` strip: one span after each.
- STEP 6, ten Ctrl-wheel notches in on the `Log X` strip, a second's wait, ten out: one span
  after each ten (`69.546 ns .. 69.666 ns`, then back on `69.114 ns .. 70.231 ns`).
- STEP 7, `u`: every strip back on `69.546 ns .. 69.666 ns` at once.
- STEP 8, `f`, one Ctrl-wheel notch in on the first strip, one out: the linear strips back on
  `0 .. 100 ns`, the `Log X` strip on `1 ps .. 100 ns`, its start.

On the copy as it stood the same narrow drag is the closing reader's F1 (the `Log X` strip
stepped by itself from STEP 4 on); the suite's rows `K2187-16` hold it. The default session
log the start wrote in `/tmp` is removed; the harness removes its own scratch home.

### A fence that names my new proc (found by this pass's own queue)

`test_wave_grid` row `GZP33` ("every proc that loads or switches data is classified") was red
in the queue's first run: `1 FAILED (773 passed)`, `{wviewer::db_xlow {}}`. The new proc
borrows a database by its number and puts the current one back, as `wviewer::db_xrange` does;
it is added to the fence's list `gzr_borrow` beside it, with one comment
(`tests/headless/test_wave_grid.tcl`, three lines in, one out). Run again on both arms: in the
table. **For the join**: item N1 changed other lines of that suite (none within 300 lines of the list, by
the hunk headers of `git diff 5482231da` in `/home/analog/g12n1`); the merged list must name both `wviewer::db_xrange` and `wviewer::db_xlow`.
No other suite names `wviewer::db_xrange` in a list (searched `tests/headless/`); the six other
suites that read the viewer file for database switches were run on the display after the new
proc came in (the table's last six rows).

### What was left out, and why

- **The reader's `q5.tcl` part AC as a row.** The ruling asks "30 steps byte for byte as
  before the pass while the linear strip's lower end is above zero". By the reader's own files
  (`Kv/c1/out/q5_ac_pre.txt`) that is the first three steps: the fourth takes the linear strip
  to `-12.6 Hz`, an end below zero, which L2 itself replaces. The three steps were byte for
  byte before the last pass too, so no row of them can be seen red. Measured instead by a copy
  of the probe's AC part on the final code (`/home/analog/gbs15/R12/K/q5ac.tcl`):
  the 30 steps on the final code are byte for byte the reader's file of after the repair pass
  (`Kv/c1/out/q5_ac_after.txt`, 31 lines; my output `logs/q5ac_final.ac`); the start and the
  steps 1 to 3 are byte for byte as before the passes (`q5_ac_pre.txt`). Steps 4 and 6 leave
  the linear strip below zero (`-12.6 Hz`, `-324 Hz`), and there L2 itself puts the `Log X`
  strips on the sweep's first frequency (1 Hz), so from step 4 on no line can equal the file
  of before. No step of this sequence hands a lower end between zero and the first frequency
  from the linear strip to a `Log X` strip, so L2 changes no line of it: that case is held by
  the noise rows `K2187-17` (by real keys) and by the pure row `K2187-A ONLY AN END WITH NO
  PLACE`. **Say if a row of the first three steps was meant all the same.**
- **L5**: nothing was needed (above).
- **The other end of L3** (forty notches out past the powers a number holds), **F3, (b), (d)**:
  Limits lines, as ruled. **F4**: card O5, as ruled.
- **The time on 2,000,001 points in a row**: in this receipt only, as ruled.

### Runs of the pass

Every start through `sh /home/analog/gbs15/R12/ok_to_run.sh && nice -n 15 ionice -c 3 ...`, one
process tree at a time, on a private display or `--nogui`; the guard waited: never (no wait line in any queue of the pass). The
suite's and the code's last edits precede every run in the table, except that `test_wave_grid`
and the stamp fence were run again after their own last edits (the cells are those runs).

| suite | `--nogui` | the display | `--logdir` | 1366x768 |
|---|---|---|---|---|
| `test_wave_wheel_two_scales_2187` | 11 | 112 | 113 | 112 |
| `test_plot_selected_gone_2188` | 5 | 45 | 45 | 45 |
| `test_wave_log_strip_own_x_2073` | 5 | 14 |  |  |
| `test_wave_zoom_other_scale_2141` | 10 | 72 |  |  |
| `test_reload_selected_gone_2139` | 14 | 41 |  |  |
| `test_wave_axes_form_strip_2142` |  | 64 |  |  |
| `test_wave_wheel_axis_1910` |  | 137 |  |  |
| `test_wave_sharedx_user_strip_2082` |  | 34 |  |  |
| `test_wave_axis_zoom` |  | 374 |  |  |
| `test_wave_zoom_steps_1917` |  | 125 |  |  |
| `test_wave_fit_zoom_undo_1922` |  | 161 |  |  |
| `test_wave_subwindows` |  | 610 |  |  |
| `test_wave_viewer` |  | 535 |  |  |
| `test_ase_saved_results_1705` |  | 92 |  |  |
| `test_replace_plot_step_2140` |  | 21 |  |  |
| `test_wave_cursor_crossdb` |  | 93 |  |  |
| `test_wave_grid` | 520 | 774 |  |  |
| `test_wave_overlay_latest_1780` |  | 801 |  |  |
| `test_startup_quiz` | 641 | 726 |  |  |
| `test_issue_stamp` | 102 | 102 |  |  |
| `test_results_select` |  | 378 |  |  |
| `test_op_annot` |  | 493 |  |  |
| `test_wave_casemode` |  | 134 |  |  |
| `test_annot_show_menu` |  | 36 |  |  |
| `test_wave_reload_1766` |  | 43 |  |  |
| `test_ase_replace_keeps_1765` |  | 274 |  |  |

26 suites; every cell is the count of passed checks of a run that printed `RESULT: ALL PASS`.

### `git status --short` of my copy, after the pass

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/2139-ctrl-r-says-that-the-selected-result-is-gone-and-the-title-follows-what-is-in-view.md
 M doc/claude/issues/2141-waveform-viewer-a-zoom-or-a-pan-on-one-strip-hands-its-x-window-to-the-others-in-their-own-scale.md
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/headless/test_wave_grid.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2187-waveform-viewer-a-wheel-notch-or-an-arrow-key-on-two-scales-steps-the-pointed-strip-and-hands-its-window-to-the-others.md
?? doc/claude/issues/2188-with-the-selected-saved-result-out-of-reach-the-plot-button-alt-shift-p-and-a-direct-plot-say-so-and-the-title-follows.md
?? doc/claude/left_1915_batch/receipts/R12-K-fix.md
?? tests/headless/test_plot_selected_gone_2188.tcl
?? tests/headless/test_wave_wheel_two_scales_2187.tcl
```

## Small pass (rulings12_Kc2)

Started 12:36:55 by `date` (limit 25 minutes; the guard's waits do not count: the guard waited 1 time(s), 120 s in all, for the load of other sessions);
this section was written at 12:50:11. The driver's rulings
`/home/analog/gbs15/R12/rulings12_Kc2.md` (M1 to M3) on the second closing reader's report
(`/home/analog/gbs15/driver/verify12_Kc2.md`, probes in `/home/analog/gbs15/R12/Kv/c2/`: read,
never written). Two things the last pass built as ruled are taken back to the narrower rule;
nothing new is built. Changed: my own procs of `src/wave_viewer.tcl` (`wviewer::x_with`,
`wviewer::x_one_window`, `wviewer::x_end_tol`, three comments; 40 changed lines against the
copy as it stood, kept in `/home/analog/gbs15/R12/K/pre4/`), the suite
`tests/headless/test_wave_wheel_two_scales_2187.tcl`, issue 2187, one bullet of
`doc/claude/TEST_LESSONS.md`, this receipt. L1's closed
HIGH (rows `K2187-16`), L2 and L4 stand as built. Nothing committed; `src/callback.c` and
`src/draw.c` untouched.

### Built, per ruling

- **M1: L3 is TAKEN OUT.** `wviewer::x_with` loses the lines of the strip that "waits". A
  `Log X` strip for which the pointed window has no place at all is left on its window
  (`wviewer::x_handed` hands nothing, as since the repair pass) and is NOT with the pointed
  strip: it steps by itself, as before the last pass. No memory of "who was with" is built.
  Rows: `K2187-21` (the reader's `r2.tcl`, parts `apart` and `apartw`, by real keys and
  Shift-wheel notches: a `Log X` strip typed `1 .. 2 ns` beside two linear strips on
  `0.3 .. 0.5 ns` is back on `1 .. 2 ns` after thirty one way and thirty back, three orders,
  with a check that the window did go left of the lowest time);
  `K2187-A ...A LOG X STRIP WITH NO PLACE FOR THE POINTED WINDOW IS NOT WITH IT` (pure; the
  row `...A STRIP THAT WAITS IS STILL WITH` is gone); `K2187-18` turned to what is true now,
  with a comment naming the ruling: the two linear strips are back on `0.3 .. 0.5 ns` to eight
  figures, the `Log X` strip is left behind. Issue 2187's first Limit says so again; its Open
  7 and card O6 are new.
- **M2: the eight-figure allowance only ACROSS scales.** `wviewer::x_one_window` takes
  `wviewer::x_end_tol` into account only where the handed window came from a strip of the
  other scale; between two strips of one scale a millionth of the window alone decides, as
  before the last pass. `wviewer::x_end_tol` lost its third argument (its one-scale arm had
  no caller left). Rows: `K2187-22` (the reader's `r4.tcl` by real events: two linear strips
  typed 15 hundredths of a window apart at 9 ms and at 90 us, one key Right, one Shift-wheel
  notch, one Ctrl-wheel notch: the second strip stays apart, six rows);
  `K2187-A ...BETWEEN TWO STRIPS OF ONE SCALE THE MILLIONTH OF THE WINDOW ALONE DECIDES`
  (pure; its last figure holds the Limit: a `Log X` strip that far from the pointed linear
  one counts as with it). Rows `K2187-16` are green (table). The table of
  `withprob2.py` in the last pass's section stands: the script asks the across-scales test
  only (both of its calls pass `cross`), and that test's expressions are untouched; it was
  not run again.
- **M3: papers.** Issue 2187: the sentence of "with" and its card 4 say "after a box or a pan
  that LEFT the strips on one span"; three new Limits lines (F4: the lowest X is read from the
  front where a data set's first value is below its last, and a data set whose X goes up and
  down between them is read as if it ascended; M2: far out in time across scales; F2: a
  middle-button drag below zero leaves the `Log X` strip where it was); Open 5 gains F2's
  measurement; Open 7 new; stamp `open=7`. This receipt: cards C4 (the same words), O2 (F2's
  measurement), **O6 new** (OPEN, `build`, second batch, together with O2), the head note and
  the driver's list. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- **Row `K2187-19`, what is true** (M3, the reader's F5): it was never seen red for the reason
  it names (an equality with the walk). On the code before the last pass its group stops at
  the first call (`invalid command name "wviewer::db_xlow"`), which is all that the red run of
  the last pass showed. It has no fixture whose X goes up and down, where the front read and
  the walk differ (the reader's F4: now a Limit of issue 2187).

### The rows and how each was seen red

The new and the turned rows were run on the code as it stood, before any line of
`src/wave_viewer.tcl` was changed (`logs/red5.*`, a private display):
**`11 FAILED (114 passed)`**: `K2187-A` 2 of 2; `K2187-18` 1 (the `Log X` strip came back:
the rule that is taken out); `K2187-21` 2 of 3 (the keys, and the Shift-wheel order that goes
left first: the typed strip read the pointed strip's window; the third order goes right
first, over the data, and is green before and after: a control); `K2187-22` 6 of 6 (the
second strip was put on the first strip's window). On `--nogui`: `2 FAILED (10 passed)`, the two `K2187-A` rows.

### Runs of the pass

Every start through `sh /home/analog/gbs15/R12/ok_to_run.sh && nice -n 15 ionice -c 3 ...`, one
process tree at a time, on a private display or `--nogui`. The code's and the suite's last
edits precede every run in the table.

| suite | `--nogui` | the display | `--logdir` | 1366x768 |
|---|---|---|---|---|
| `test_wave_wheel_two_scales_2187` | 12 | 125 | 126 | 125 |
| `test_plot_selected_gone_2188` | 5 | 45 | 45 | 45 |
| `test_wave_log_strip_own_x_2073` | 5 | 14 |  |  |
| `test_wave_zoom_other_scale_2141` | 10 | 72 |  |  |
| `test_reload_selected_gone_2139` | 14 | 41 |  |  |
| `test_wave_grid` |  | 774 |  |  |
| `test_wave_zoom_steps_1917` |  | 125 |  |  |
| `test_wave_fit_zoom_undo_1922` |  | 161 |  |  |
| `test_wave_subwindows` |  | 610 |  |  |
| `test_wave_viewer` |  | 535 |  |  |
| `test_startup_quiz` | 641 | 726 |  |  |
| `test_issue_stamp` | 102 | 102 |  |  |

12 suites; every cell is the count of passed checks of a run that printed `RESULT: ALL PASS`.

### `git status --short` of my copy, after the pass

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/2139-ctrl-r-says-that-the-selected-result-is-gone-and-the-title-follows-what-is-in-view.md
 M doc/claude/issues/2141-waveform-viewer-a-zoom-or-a-pan-on-one-strip-hands-its-x-window-to-the-others-in-their-own-scale.md
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/headless/test_wave_grid.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2187-waveform-viewer-a-wheel-notch-or-an-arrow-key-on-two-scales-steps-the-pointed-strip-and-hands-its-window-to-the-others.md
?? doc/claude/issues/2188-with-the-selected-saved-result-out-of-reach-the-plot-button-alt-shift-p-and-a-direct-plot-say-so-and-the-title-follows.md
?? doc/claude/left_1915_batch/receipts/R12-K-fix.md
?? tests/headless/test_plot_selected_gone_2188.tcl
?? tests/headless/test_wave_wheel_two_scales_2187.tcl
```
