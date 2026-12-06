# R3-fix: the repair pass on the viewer part of `487f1958f`

Repair agent, 2026-12-06, started 04:46 machine time, box 40 minutes. Worked in the built
copy `/home/analog/gopwx` (no `.git`, no C changed, nothing built). Nothing was written in
`/home/analog/gopw`. Probes, logs and this receipt: `/home/analog/gbs15/R3/`. The
reviewer's probes were copied from `/home/analog/gbs15/RR/V/` and run unchanged
(`tabs_parent.tcl` alone had its source path pointed at the copy; it was not run).
Every xschem went through `run_suites.sh` or `gated_xschem.sh`, private Xvfb with
openbox, `nice -n 15 ionice -c 3`, one at a time.

"The tree before" below is the viewer file as committed
(`git -C /home/analog/gopw show 487f1958f:src/wave_viewer.tcl`, kept as
`wave_viewer.before.tcl`), laid into the copy for one run and taken out again
(`cmp` with `wave_viewer.cured.tcl` after each swap: equal).

## H1. A zoom made by hand in a tab is lost at a keep or a release made while it is hidden: CURED

Before (the reviewer's logs `RR/V/tabs_keep.log`, `tabs_keep_every0.log`,
`tabs_release.log`; my row log `red_1922_disp_rows.log`): tab 1 comes back
`{0 1 1 2} {0 1 1 2}` with no strip known as zoomed (after a release `{0 1 3 6}` twice),
where the same gestures with no tab switch leave `{0.2498 0.4573 1.2507 1.5503}
{0.2498 0.4573 1 2}`, zoomed `{x y} x` (after a release strip 1 at Y `3.9 4.2`).

Cure, in `wviewer::graphs_rewrite`: when the rewrite changes the strips of a tab that is
not on screen, that record's `seen` (the `wviewer::view_take` answer `wviewer::tab_freeze`
noted) is handed through `wviewer::view_follow` with the strips before and after, so each
record names the traces its strip has now. That is the rule `wviewer::drawn_follow`
applies for the tab on screen. Nothing else in the tab procs changed.

After (`tabs_keep_after.log`, then all legs once more in `tabs_all_after.log`,
`tabs_every0_after.log`): keep leg C equals Cctl and release leg R equals Rctl, number
for number and in what is known as zoomed; the same with `hold_manual ... 0`.

Rows (`test_wave_fit_zoom_undo_1922`, display arm, after FT6 so that each leg makes and
closes its own second tab, as the reviewer's probe does):
- FT9, four checks: for `every` 1 and `every` 0 the judge with no tab switch (teeth:
  traces are kept, strip 0 is not the fitted window, strip 1's X is the box's, zoomed
  `{x y} x`), then the same with a second tab on screen at the keep.
- FT10, two checks: the judge of the release (waveforms kept, a box, release, the next
  run three times as high) and the same with a second tab on screen.
Red on the tree before: FT9 (every 1), FT9 (every 0), FT10, each `{0 {{} {}}}` where
`{1 {{x y} x}}` is expected (`red_1922_disp_rows.log`). The three judges are green there.

The real doors: Ctrl-R (`wviewer::reload`) was driven end to end in the fixture, see
"The real door" below. `ase::ui::auto_plot` under Replace, `ase::ui::dp_finish` and the
overlay key were not driven; the keep they make (`hold_manual`, both kinds) was.

## M1. The body zoom-out and the X pan write a window nobody judged: CURED

Before (the reviewer's `q3_zt_x_outb.log`, `q3_dlg_x_wctrl.log`, `q3_ar_y_outb.log`,
`q3_zt_x_pans.log`: rc=124; my `red_1922_disp_rows.log`: the suite ends at row FX14 with
`FATAL: signal 15`, rc=124, FX8 being the last `ok:` line).

Cure: `wviewer::step_ends` (new, pure) runs the command that works a new window out and
answers its two ends, or `{}` when an end is refused by `wviewer::finite_num`, when
`wviewer::ends_why` says `same` or `far`, or when the command fails.
`wviewer::wheel_zoom`'s body arm asks it for the X of each strip and for the Y of the
pointed strip (`wviewer::zoom_about`), `wviewer::pan_x` for the X of each strip
(`wviewer::pan_about`, new, pure: the same arithmetic the pan had, so a pan that is taken
writes the numbers it wrote). A refused axis is not written and does not count as
changed; as in the one-axis arms the strip's shown X is still what goes into its model
when another strip or axis of the gesture moves (D7), and nothing is said.
`wviewer::zoom_step` needed no change: a `wheel_zoom` that answers 0 already gives the
undo point back and writes no line. The Z key and View > Zoom Out go through it.

The judgement is per axis and per strip, not per strip as a whole: with X refused on one
strip, the X of the other strips and the Y of the pointed strip still step. Leaving the
whole pointed strip alone when only its Y is refused would have left its X behind the
other strips of the stack.

One thing this changes beyond the stall: a step whose new ends are ONE number (a zoom or
a pan of a window of no width) was written and counted as a step; it now moves nothing,
answers 0 and is no undo step.

After: `q3_*_after.log` (see "The reviewer's probes once more").

Rows (`test_wave_fit_zoom_undo_1922`, display arm, after FX8 and last of all; each name
starts "(stalls on the tree before)"):
- FX14: strip 0 typed to X -8e307 to 8e307, one body zoom-out step: answers 1, every end
  finite, strip 0's X left, strip 1's X and strip 0's Y stepped, one undo step, one line,
  nothing said.
- FX15: both strips that wide in X and strip 0 in Y too: answers 0, windows and model as
  they were, no undo step, no line, nothing said; a zoom-in step after it is a step.
- FX16: thirteen real Shift+wheel notches: twelve move the window (X max past 1.7e308),
  the thirteenth moves nothing, every end finite, nothing said; `pan_x` up answers 0 and
  down answers 1.
Red on the tree before: the run never comes back from FX14 (rc=124). FX15 and FX16 are
therefore not reached there; the pan's own stall before the cure is the reviewer's
`q3_zt_x_pans.log`. The 3181-step loop is not a row and was not run again.

## M2. `wviewer::apply_range` judged two ends only when both came in one call: CURED

Cure, in `wviewer::apply_range`: for each axis with one end given, the other is taken
from the strip's model as read before anything is written (and before the fold, so a
refused call is still a no-op); the pair is then judged by `wviewer::ends_why` as a pair
given together: `far` refused, and under `how` `typed` `same` refused and a pair the
larger first written back in order (both ends). An end the model holds no finite number
for (an automatic end) gives nothing to judge by and the given end is written as it
comes. The two sentences are the ones the proc had, word for word.

Rows: FX10 (under the recorders, beside FX5: `-1e308` held and `1e308` given on X, the
other way round on Y, `0.5` beside `0.5`, `10` beside `010`: 0 each, nothing written, the
sentence whole; and one end beside an automatic end is written), FX13 (the real door,
beside FX6: `0.2 0.5`, then x1 `0.9`: the strip and the model read `0.5 0.9`; then x2
`0.7`: `0.5 0.7`). Red on the tree before: FX10 and FX13 (`{0.9 0.5}` on strip and
model). FX10 does not stall the old tree because the model is staged with the real
`set_graphs` and no rebuild.

## L1, L2. The Axes dialog judges and orders only a pair the user changed in it: CURED

Cure, in `wviewer::axes_ok`: a pair whose two fields (trimmed) still read what the
strip's model holds for those two ends is skipped by the judging loop and written back as
it stands. Each field is still checked alone by `wviewer::finite_num`, as before.
"Changed" is textual: `0.5` retyped as `5e-1` is a changed pair and is judged.

Rows: FX9 (beside FX4, recorders: model X `0.5 0.5`, Y typed: the dialog closes and the
rebuild is asked; the same strip with X typed `0.7` and `7e-1`: stays up with the
equal-limits sentence), FX12 (beside FX6, real: strip 1 holds Y `1.6 1.2` from the pan
row, X typed: Y stays `1.6 1.2` on the strip and in the model). Red on the tree before:
both.

## L3. A pan notch past the end of the number line: CURED

Cure, in `wviewer::apply_range`: under `how` `pan` an end that is no finite number
answers 0 before the sentence. The `far` sentence under `pan` is as it was (row FX5
`far-pan` holds it). Row FX11 (`{} {} 1.7e308 Inf pan` and the mirror: 0, nothing
written, nothing said). Red on the tree before (the typed door's sentence was said).

## L4. A row for `wviewer::close_tab`'s new road: DONE

Row FT11: a box on tab 1, a second tab, the next run arriving there, that tab (on screen)
closed: one tab left, tab 1, reading as the judge with no tab switch and known as zoomed
as there. Green on the tree before, as the reviewer's leg B was: the road was right and
had no row. Its teeth against a `close_tab` that rebuilds plain were NOT shown by a
break made on purpose (time).

## L5. `dataser` declared: DONE

`variable dataser; array set dataser {}` in the namespace header beside `zoomstep`, with
a comment naming who raises, reads and drops it. No behaviour.

## Sentences, new or changed

None is new and none changed. Two sentences are now said in more cases (an end given
alone, M2), word for word as they were:
- `wviewer::apply_range: x1 '-1e308' and x2 '1e308' are further apart than a number can hold; give two ends closer together. Nothing was changed.`
- `wviewer::apply_range: x1 and x2 are the same number (0.5), a window of no width; give two ends that differ (or {} for both to leave the axis as it is). Nothing was changed.`
One is said in fewer cases (L3: not for a wheel notch):
- `wviewer::apply_range: y2 'Inf' is not a finite number; type a plain decimal number such as 0.25, -3 or 1e-6 (or {} to leave that end as it is). Nothing was changed.`
The Axes dialog's two sentences are said only about a pair changed in the dialog (L1).

## The real door of H1: Ctrl-R, driven end to end

Probe `reload_door.tcl` (the reviewer's `tabs.tcl` helpers; the result file is written
again and `wviewer::reload` is called, which makes the release, the load and the settle
itself). Legs: waveforms kept, a box on strip 0, then Ctrl-R, with no tab switch (RLctl)
and with a second tab on screen at the Ctrl-R (RL).
- Tree before (`reload_door_before.log`): RLctl ends `{0.2498 0.4573 1.2507 1.5503}
  {0.2498 0.4573 3.9 4.2}` zoomed `{x y} x`; RL comes back `{0 1 3 6} {0 1 3 6}`, no
  strip known as zoomed.
- After (`reload_door_after.log`): RL-back equals RLctl-end, number for number and in
  what is known as zoomed.
Not driven: `ase::ui::auto_plot` under Replace, `ase::ui::dp_finish`, the overlay key
(they need a finished run of the session; not attempted inside the box). Three suites
that drive those roads without a tab switch were run and are green (below).

## The reviewer's probes once more (after the cure, display arm)

- `tabs.tcl`, all fourteen legs in one run (`tabs_all_after.log`, rc=0): A-end and
  A-again equal Actl-end; B-end equals Bctl-end; D-back, D-u, D-U equal Dctl-run, Dctl-u,
  Dctl-U; D2 the same against D2ctl; E-back equals E-box; F-back equals Bctl-end;
  C-back equals Cctl-end; R-back equals Rctl-end. `tabs_every0.tcl`
  (`tabs_every0_after.log`): C-back equals Cctl-end.
- `doors.tcl` (`doors_after.log`, rc=0): every line equals the reviewer's `doors.log`
  but two: the dialog on a strip whose model X is 0.5 to 0.5 with Y typed now closes
  (`up=0 err=`), and the dialog with X typed over a Y held `1.6 1.2` leaves
  `wins1=0.2 0.8 1.6 1.2 model1=0.2 0.8 1.6 1.2`.
- `oneend.tcl` (`oneend_after.log`, rc=0): `0.2 0.5` then x1 `0.9` reads `0.5 0.9`;
  then x1 `0.5` answers 0 with the equal-ends sentence; fourteen notches of the Y pan
  from -8e307 to 8e307 end at `1.6e307 1.76e308` and say nothing; `-1e308 1` then x2
  `1e308` answers 0 with the far-apart sentence.
- `q3.tcl`, the four legs that stalled (rc=124 in the reviewer's logs), each rc=0 now
  with `nonfinite=` empty: `q3_zt_x_outb_after.log` (the body zoom-out: strip 0's X
  left, its Y and strip 1's X stepped, depth 2), `q3_dlg_x_wctrl_after.log` (the real
  Ctrl+wheel after the dialog), `q3_ar_y_outb_after.log` (Y wide: X of both strips
  stepped, strip 0's Y left), `q3_zt_x_pans_after.log` (fifteen Shift+wheel notches:
  strip 0 stops at X max 1.76e308, strip 1, which was not typed wide, goes on).
- `q3loop.tcl` was not run again (the 3181-step loop).

## Suites (the copy, one at a time, private Xvfb with openbox, 1920x1080x24)

| suite | no display | display |
|---|---|---|
| test_wave_fit_zoom_undo_1922 | PASS 40 | PASS 161 (was 146) |
| test_wave_zoom_steps_1917 | PASS 19 | PASS 125 |
| test_wave_grid | PASS 510 | PASS 764 |
| test_wave_wheel_axis_1910 | PASS 18 | PASS 137 |
| test_wave_tabs | PASS 56 | PASS 174 |
| test_wave_axis_zoom | PASS 200 | PASS 371 |
| test_ase_plot_outputs | 1 FAILED, 129 passed | 1 FAILED, 293 passed |
| test_wave_cursor_crossdb | PASS 93 | PASS 93 |
| test_wave_overlay_latest_1780 | PASS 167 | PASS 801 |
| test_wave_snap | PASS 64 | PASS 106 |
| test_wave_subwindows | PASS 302 | PASS 610 |
| test_wave_undo_view_1781 | PASS 8 | PASS 50 |
| test_wave_viewer | PASS 59 | PASS 535 |
| test_ase_replace_keeps_1765 | PASS 78 | PASS 274 |
| test_wave_reload_1766 | PASS 8 | PASS 43 |
| test_ase_current_repair | PASS 51 | PASS 54 |

The first seven are the ones asked for; the next six name a proc I changed
(`/usr/bin/grep -lE 'graphs_rewrite|wheel_zoom|pan_x|apply_range|axes_ok|zoom_about'`);
the last three drive the keep and the release. Logs: `fin_<suite>_nogui.log`,
`fin_<suite>_disp.log`.

`test_ase_plot_outputs`, both arms, one red: `group PO16 ABORTED -> fatal: not a git
repository`. The copy has no `.git`; the row asks git. Not my change and not run in the
clone (read-only for me): to be read off the gate there.

The fifteen new checks of the 1922 suite are all on the display arm; the no-display arm
names them in its `skip:` line (`FX1 to FX16`, `FT0 to FT11`).

`tclsh tests/headless/issue_stamp.tcl` in the copy: `ok (0 problems; ... NOT VERIFIED --
none: history absent)`; the `tree=` of the stamps cannot be resolved without `.git`.
`info complete` is 1 for `src/wave_viewer.tcl` and the suite.

## Red first

- `red_1922_disp_rows.log` (the new suite on the tree before, through
  `gated_xschem.sh`, `timeout 110`): FAIL FX9, FX10, FX11, FX12, FX13, FT9 (every 1), FT9
  (every 0), FT10; then the run stops inside FX14 with `FATAL: signal 15`, rc=124 (149
  `ok:` lines, the last of them FX8).
- `red_1922_disp.log`: the same through `run_suites.sh`: `TIMEOUT ... (after 240s)`.
- `mut_close_tab_1922_disp.log`: `wviewer::close_tab` made to rebuild plain
  (`wave_viewer.mut_close_tab.tcl`): FT11 alone is red, `{1 1 1 0 {{} {}} 0}`.
- Not shown red by a run: FX15 and FX16 (the tree before never gets past FX14).

## Files changed

src/wave_viewer.tcl
tests/headless/test_wave_fit_zoom_undo_1922.tcl
doc/claude/specs/waveform_viewer.md
doc/claude/specs/waveform_viewer_tabs.md
doc/claude/issues/1922-waveform-viewer-fit-leaves-the-axes-automatic-and-every-zoom-is-an-undo-step.md

Not changed (allowed, not needed: no fence of theirs went red):
`tests/headless/test_wave_zoom_steps_1917.tcl`, `tests/headless/test_wave_grid.tcl`,
`tests/headless/test_wave_wheel_axis_1910.tcl`.

`/home/analog/gbs15/R3/R3.patch` is `diff -u` of the five files against `487f1958f`
(labels `a/` and `b/`). The copy's `src/wave_viewer.tcl` is the cured file
(`cmp` with `wave_viewer.cured.tcl`: equal, after the last swap).

By symbol, `src/wave_viewer.tcl`: `wviewer::graphs_rewrite` (H1), `wviewer::step_ends`
and `wviewer::pan_about` (new), `wviewer::wheel_zoom`, `wviewer::pan_x` (M1),
`wviewer::apply_range` (M2, L3), `wviewer::axes_ok` (L1, L2), the namespace header
(L5). The suite: `wrrun` cut out of `realrun` (the same writer), `keeprun`,
`releaserun`, `finite_all`, `tabnew`, `tabsel`, `tabclose` (new helpers), rows FX9 to
FX16 and FT9 to FT11, the header and the `skip:` line.

The issue file's stamp line is untouched (`open=4`): the pass opened nothing and closed
no numbered item of its "Open" list. One of its "Limits" was rewritten (a later zoom out
from a very wide window), and a section for this pass was added.

## What is left

- L6, L7, the reviewer's "Not confirmed" list, the engine's redraw, ASE-L: not touched,
  as told. Of these, "Not confirmed" 2 is the nearest to H1: `wviewer::ovl_tidy_model`
  and `wviewer::hist_pin_kind` also rewrite hidden records, not through
  `wviewer::graphs_rewrite`, and their `seen` does not follow. Not probed here.
- The real doors `ase::ui::auto_plot`, `ase::ui::dp_finish` and the overlay key with a
  hidden tab: not driven.
- The engine's own gestures (a box, a drag over the axis numbers, the keys the engine
  handles) from a window near the largest number: not probed and not changed. The
  one-axis arms were already safe by the reviewer's table.
- A quiz question: none was due (no new thing the user does; the bank is not mine to
  change in this pass).

## Lessons worth keeping (for `doc/claude/TEST_LESSONS.md`; I did not edit it)

1. `run_suites.sh` prints no row of a suite it ends with `TIMEOUT`. A red-first log for
   a row that stalls the old tree has to be taken through `gated_xschem.sh ... --script
   <suite>.tcl` under `timeout`, where the `ok:` and `FAIL:` lines before the stall are
   kept.
2. A recorder put in the place of `wviewer::set_graphs` also sees the write of the fold
   (`wviewer::capture_live_view_state` always writes through it), so a row about a door
   that IS taken must ask whether `regenerate` is in the recorder's list, not compare
   the list whole.
3. To stage "the model holds this, the rect does not" under such recorders, call the
   renamed real writer (`wviewer::__fx_set_graphs`) and no rebuild: a row about a window
   the engine cannot draw is then red on the old tree without stalling it.

## Faults of my own

- The first red-first run went through `run_suites.sh` (lesson 1): 240 s spent for a
  log that says `TIMEOUT` and no row. Repeated through `gated_xschem.sh`.
- For the red-first runs and two probes the copy's `src/wave_viewer.tcl` was swapped for
  the committed file (and once for a mutant) and swapped back, four times; each swap
  back was checked with `cmp`. While the first of them ran in the background I changed
  only documents.
- FT9, FT10 and FT11 make and close a second tab of their own after FT6 instead of
  using the suite's second tab "beside FT7/FT8" in the file: they sit right after FT6,
  before FX8.
- FT10 makes the release with `wviewer::hold_release`, the load and
  `wviewer::hold_settle` by hand, not through `wviewer::reload`; the real door is held
  by the probe above only, not by a row.
- The M1 cure also turns a step on a window of no width into no step (said under M1);
  no row holds that side.

## Time

04:46 to 05:10 machine time, inside the box of 40 minutes.

## Follow-up: the two siblings of H1 (05:10 to 05:15, box 15 minutes)

Asked: `wviewer::ovl_tidy_model` and `wviewer::hist_pin_kind` rewrite hidden tab records
outside `wviewer::graphs_rewrite`; measure each by the gesture a hand makes, cure the one
that reproduces. Both were measured on the copy as cured above, by the real doors, and
**both are REFUTED. Nothing was changed**: no source, no row, no document. `R3.patch` was
made again and is byte for byte the first one.

Probe `sib.tcl` (the reviewer's `tabs.tcl` helpers; `wviewer::overlay_latest` and
`wviewer::reload` are called as the keys call them, after the result file is written
again). Logs `sib_before.log` (the box) and `sib_xstep.log` (one wheel step in X, Y
automatic), both rc=0.

**`wviewer::hist_pin_kind`: REFUTED.** By reading it writes the `undo` and `redo` steps
of a hidden record and never its `layout`, so the trace names `seen` is matched against
do not change on it; and a step's own view (`wviewer::step_view`) is by strip index and
names no trace. Measured through the overlay key, which calls it (`wviewer::hist_pin`):
a box in tab 1, tab 2 on screen, the overlay key, tab 1 again (leg OV; the hidden
record's steps were pinned, `hidden-step-pins=2`). OV-back reads
`{0.2498 0.4573 1.2507 1.5503} {0.2498 0.4573 1.2 2.8}`, zoomed `{x y} x`, two traces
per strip: the control OVctl-end, number for number. With a wheel X step in the place of
the box (OZ): `{0.04996 0.84996 1.1 3.6}` twice, zoomed `x x`, equal to OZctl-end.

**`wviewer::ovl_tidy_model`: REFUTED.** It does change a hidden record's trace names (a
later version of a waveform goes: two traces per strip become one) and `seen` does not
follow. The zoom survives all the same: the strip that comes back is matched to its
record as a strip whose traces changed (`wviewer::view_map`, rule 3) and keeps the axes
that were moved, which is exactly how the tab on screen is treated on that road
(`wviewer::unpin_and_tidy` reads its view before the tidy). Measured through Ctrl-R on a
tab that holds versions: the overlay key, a box, tab 2 on screen, Ctrl-R with the next
run, tab 1 again (leg TD). TD-back reads `{0.2498 0.4573 1.7522 2.6508}
{0.2498 0.4573 3.9 4.2}`, zoomed `{x y} x`, one trace per strip; TD-u `{0 1 3 6}` twice;
TD-U the first again: each equal to TDctl-end, TDctl-u, TDctl-U, with the undo depth.
With a wheel X step (TZ): `{0.04996 0.84996 3.2 5.5}` twice, zoomed `x x`, and `u`,
equal to TZctl. By reading only (`wviewer::view_entries`; not measured): making `seen`
follow there would turn "traces changed" into "the same strip", which on a strip zoomed
in X alone, with no load after the tidy, keeps the Y as shown where the tab on screen
fits it again. So the follow is not needed there and could make the hidden tab differ
from its control.

Seen on the way, not H1's family and not changed: the overlay key pressed while tab 2 is
on screen takes its undo point in tab 2's history. Tab 1 gets the versions with no step
of its own (depth `1 0` where the control has `2 0`), so `u` in tab 1 then takes back
the box and the versions together (OV-u: `{0 1 1 2}` twice, one trace per strip, on the
kept run), where with no tab switch `u` takes back the overlay alone. `U` gives both
back. Whether a window-wide key should be a step of every tab is a decision, not a
repair; not measured on the parent commit.

**Every write of a frozen record in `src/wave_viewer.tcl`** (`/usr/bin/grep -n` for
`set tabstash($token)`, `dict set rec layout`, `dict set lay graphs`):
- `wviewer::graphs_rewrite` (strips): follows (H1).
- `wviewer::ovl_tidy_model` (strips): does not need to (measured above).
- `wviewer::hist_pin_kind` (`undo`, `redo` steps only): does not need to.
- `wviewer::hist_rewrite` (`undo`, `redo` steps only): does not need to.
- `wviewer::hold_settle` (puts back the whole stash `wviewer::hold_release` saved, each
  record with the `seen` it had): does not need to.
- `wviewer::tab_freeze`, through `wviewer::select_tab`, `wviewer::new_tab`,
  `wviewer::close_tab` (strips and `seen` read at the same moment): follows.
- `wviewer::restore_tabs` (records from a state file, no `seen`: the plain rebuild):
  does not need to.
- the seed of a new window and `wviewer::forget`: no hidden record.
Missed: none found. `wviewer::tab_thaw` writes the live model, not a record.

Suites once more (the files are the ones of the first pass; `cmp` of the viewer file with
`wave_viewer.cured.tcl`: equal), no display / display, logs `fin2_*`:
test_wave_fit_zoom_undo_1922 40 / 161, test_wave_tabs 56 / 174,
test_wave_overlay_latest_1780 167 / 801 (the one suite that names either proc; there is
no `test_overlay_latest_1780`), test_wave_grid 510 / 764. All PASS.

Files changed by the follow-up: none.
