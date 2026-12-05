# Receipt — crew B, fix: issue 1917 (items 9, 10 and 11 of issue 1915)

Fix agent of crew B, 2026-12-05, in `/home/analog/gopw` on top of `90a238025`. Base build
`/home/analog/gb15` (`63d9e547f`), run and never edited. Probes and logs:
`/home/analog/gbs15/B/` (`run.sh`, `mutrun.sh`, `mut.tcl`, `set2.sh`, `set3.sh`,
`p_binds.tcl`, `p_before.tcl`, `logs/`). Every suite and probe ran through
`nice -n 15 ionice -c 3`, one at a time; xschem ran only through `run_suites.sh` and
`gated_xschem.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`, never on `:0`, `:99` or the
user's screen. No C was changed, so nothing was built. Nothing is committed. The full
regression was not run. No sub-agent, no copy of the clone.

## What the Shift swap is for (asked before deciding where the cure goes)

`git log -S` on the swap line and `git blame` on `waves_callback()` both end at upstream
commit `9efacd8a8` (Stefan Frederik, 2022-09-07): "Revert r2272; zoom by area plots reverse
x axis if done with Shift key pressed". It is the engine's reversed-axis gesture: a box
let go with Shift down writes the larger end first, on X and (the same test, written twice
more) on Y and on the Y-only drag over the Y numbers. So the engine stays as it is, a graph
embedded in a schematic keeps the gesture, and the cure is in the viewer.

The Alt half of item 9 has a second cause that issue 1915 does not name. `waves_selected()`
refuses every event that carries Mod1 or Mod4 (`SET_MODMASK`), and when it refuses an event
while a box is under way it ends the box (the line commented "terminate ongoing GRAPHPAN to
avoid deadlocks"). So it is not only the release: one pointer motion with Alt down kills
the box. My first cut stripped the release alone, and the row "Alt pressed during the drag
and still down at the release" stayed red in the clone; the motions are handed on without
the two bits as well.

## What the other zooms did with undo and with the log (asked before item 11)

Read first, then measured with `p_before.tcl` on the base build
(`logs/p_before.gb15.log`): the right-button box, View > Fit, the Z key, Ctrl-wheel,
Ctrl-Shift-wheel, Alt-Shift-wheel, the plain wheel, Shift-wheel and the middle-button pan
each move a window, leave the undo depth at `1 0` and write no line through
`wviewer::log_action`; `u` after each answers 1 and takes back the plot before it (two
strips become one). There was no convention to follow: no zoom of the viewer was an undo
step and none was logged. The same probe in the clone (`logs/p_before.gopw.log`): the Z
key and the three wheel zooms take the depth to `2 0`, write one `wviewer::zoom_step` line
each, and `u` leaves both strips and gives the windows back; the box, Fit and the three
pans are as on the base build.

## What I changed

`src/wave_viewer.tcl`.

- `wviewer::btn3_filter` (item 9): keeps the state of the press in the new array `b3s0`
  and hands the engine the release without Shift, Mod1 and Mod4 (`es`), when the press
  carried neither Mod1 nor Mod4. The gate of the context menu reads the state as it came.
  `b3s0` goes at the release and in `wviewer::forget`.
- `wviewer::btn3_motion` (new), bound in `wviewer::strip_bindings` to `<Mod1-B3-Motion>`
  and `<Mod4-B3-Motion>`: the canvas's generic `<Motion>` forward, without Mod1 and Mod4
  under the same condition. No `break`, as the generic bind has none
  (`p_binds.tcl`, `logs/p_binds.log`: the generic bind is `xschem callback %W %T %x %y 0 0
  0 %s`, and no tag after the canvas binds a motion).
- `wviewer::wheel_zoom`, the `y` arm (item 10): writes the pointed strip's Y and nothing
  else; the freeze of D7 no longer runs for a Y step; `mine` names that strip's Y alone.
- `wviewer::wheel`, the plain-wheel arm (a sibling of item 10): hands
  `wviewer::apply_range` Y alone. It used to hand it the X the strip showed, so one Y pan
  made that strip's automatic X a fixed one. The Up and Down arrows go the same way.
- `wviewer::zoom_step`, `wviewer::zoom_burst`, `wviewer::zoom_clock` (new; item 11), the
  variables `zoomstep` and `zoom_gap`. `wviewer::wheel` (its three zoom arms) and
  `wviewer::graph_zoom` call `zoom_step` where they called `wheel_zoom`.
  `wviewer::history_step` and `wviewer::forget` drop the burst's record.

`tests/headless/test_wave_zoom_steps_1917.tcl` (new), registered in `hcases` and `dcases`
of `tests/run_regression.tcl` with a note in each list.

Three rows of older suites read text that moved, and were brought along:
`test_wave_viewer.tcl` row G1s (the list of sequences the canvas may carry: Tk spells the
two new ones `<B3-Mod1-Motion>` and `<B3-Mod4-Motion>`); `test_wave_trace_menu.tcl` row TR5
(a regexp on the forward line of `btn3_filter`, whose state word is now `es`; it was red
with my change until the regexp followed); `test_wave_wheel_axis_1910.tcl` row WAP4 (what
the plain wheel hands `apply_range`: the two X ends are now empty).

`doc/claude/specs/waveform_viewer.md`: three paragraphs after the one on the button-1
release (the box, the Y step and the Y pan, the zoom step), the Alt-Shift-wheel bullet, the
D7 bullet, and the sentence "Shift still inverts to zoom-out" of the RMB bullet struck and
corrected (it never zoomed out; it reversed the axis).

`src/startup_quiz_bank.tcl`: question `wv-zoom-undo`, topic "Waveform viewer zoom" (the
second of that topic), kind `shipped`, with a proof over the door, the two callers and the
gap. `wv-undo` and `wv-wheel-one-axis` are still right.

`doc/claude/issues/1917-...md`: the issue file; `tclsh tests/headless/issue_stamp.tcl`
answers `ISSUE-STAMP: ok (0 problems)`.

## Red first

The suite file run with the base build, both arms
(`logs/test_wave_zoom_steps_1917.gb15.red_nogui3.log`, `...red_disp3.log`, the suite as it
ends): without a display 17 of 18 rows red (only ZA0 green); on the display 73 red, 34
green. The green ones on the base build are the fixture rows, the rows named teeth or
control, the rows that read what the strip SHOWS after a Y step (the fault of item 10 was
in the model, not on screen), and the guard rows below (ZB0's press record, ZB1 for Ctrl,
ZB4, ZB6). Red there: every ZP row; ZB1 for Shift, Alt, Ctrl-Shift, Alt-Shift, Ctrl-Alt-Shift,
Super and Super-Shift (Ctrl is green, as it should be: Ctrl never reversed or dropped
anything); ZB2; ZB3 (the drag over the Y numbers let go with Shift); ZY1, ZY2, ZY3 (after a
result with a sweep to 2 the base build shows both strips at 0 to 1), ZY4 (the model), ZY5
(strip 1's X is `0 1` in the model after one Y pan); the ZU rows except the fixture row,
the teeth rows, the control ZU9 and ZU10.
Many ZP and ZU rows are also red on the base build for a derived reason (they count undo
points, and the base build takes none), which is why each guard was shown separately.

Each guard, taken out by itself. No copy of the tree: `mut.tcl` redefines the one proc in
the running xschem with the line removed and then sources the suite (`mutrun.sh <M>`; logs
`logs/mut.M*.log`). The row that turned red, first in suite order:

- M1 `btn3_filter`, the test of the press's state: ZB4 (two rows).
- M2 `btn3_filter`, the menu gate reading `es`: ZB6.
- M3 `btn3_filter`, Shift left in the release: ZB1 (15 rows), ZB2, ZB3.
- M4 `btn3_filter`, Super left in the release: ZB1 (6 rows), ZB2.
- M5 `btn3_motion`, the test of the press's state: ZB4 (two rows). No row held it at
  first; the motion states were added to ZB4 for it.
- M6 `btn3_motion`, Super left in the motion: ZB2.
- M7 `zoom_step`, "the burst's point is still the newest": ZP5.
- M8 `zoom_step`, "nothing waits to be redone": ZP6.
- M9 `zoom_step`, the point given back when no window changed: ZP7 (two rows).
- M10 `zoom_step`, the engine's windows beside the model: ZP11 and ZU6.
- M11 `zoom_burst`, the clock that went backwards: ZP4.
- M12 `zoom_burst`, the edge of the gap: ZP3.
- M13 `history_step`, `u` and `U` end the burst: ZU2 (the row "a step, u, U and a step").
- M14, M15 `forget`: ZU11.
- M16 `wheel_zoom`, the other strips skipped: ZY1, ZY2, ZY4.
- M17 `wheel_zoom`, `mine` naming Y alone: ZY4.
- M19 `btn3_filter`, the press's record dropped at the release: no row at first; the row
  "ZB0 the record of the press is gone" was added and is red under M19.
- M18 `zoom_step`, the fold (`wviewer::capture_live_view_state`) before the point: no row
  at first. The row "ZU6 a trace made bold in the strip ..., a wheel step, u: the trace is
  still bold" was added and is red under M18 (without the fold the point lacks what the
  rect alone holds, and `u` drops the bold trace).

The mutation logs M1 to M17 are of the suite as it stood when each was run (before rows
ZB0's record, ZY5 and the bold row of ZU6 were added); M18 and M19 are of the suite as it
ends. The row names did not change in between.

After a mutation's first red row the later ZP rows are red too, because they count undo
points from the start of the band. A verifier reading a mutation log should read the first
red row.

## Suites, last run of each (after the last change to the product)

`set3.sh`, through `run_suites.sh`, display arm then `--nogui`
(`logs/rs_final_disp.log`, `logs/rs_final_nogui.log`):

| suite | display arm | no display |
|---|---|---|
| `test_wave_grid` | PASS, 762 checks | PASS, 508 |
| `test_wave_zoom_steps_1917` | PASS, 107 | PASS, 18, one `skip:` (the real viewer) |
| `test_wave_wheel_axis_1910` | PASS, 137 | PASS, 18, one `skip:` |
| `test_wave_axis_zoom` | PASS, 370 | PASS, 200 |
| `test_wave_subwindows` | PASS, 609 | PASS, 302 |
| `test_wave_viewer` | PASS, 536 | PASS, 59 |
| `test_wave_trace_menu` | PASS, 407 | PASS, 71 |
| `test_wave_undo_view_1781` | PASS, 50 | PASS, 8, one `skip:` |
| `test_wave_overlay_latest_1780` | PASS, 801 | PASS, 167, one `skip:` |
| `test_startup_quiz` | PASS, 406 | PASS, 321 |
| `test_issue_stamp` | PASS, 102 | PASS, 102 |

The new suite's figures are of its last run, alone, after the last row was added
(`logs/rs_new_final_disp.log`, `logs/rs_new_final_nogui.log`); in `set3.sh` it had 106 on
the display. `test_suite_watchdog_1403` (row W20h reads the registration lists) without a
display: PASS, 40 checks (`logs/rs_watchdog_nogui.log`).

Run once before the last product change (the Y pan) and not repeated after it,
`set2.sh` (`logs/rs_set2_disp.log`, `logs/rs_set2_nogui.log`), all PASS on both
arms except `test_wave_trace_menu` on the display (row TR5, cured, in the final set):
`test_wave_axis_menu`, `test_wave_sigbrowser`, `test_wave_cursor_crossdb`,
`test_wave_add_graph_undo`, `test_wave_clear_all`, `test_wave_empty_strips`,
`test_wave_hilight`, `test_wave_tabs`, `test_wave_modes`, `test_wave_split_strip`,
`test_ase_replace_keeps_1765`.

Not run: `test_wave_markers` (it times out under `run_suites.sh`, issue 1488) and
`test_wave_sigbrowser_keys` (red on the base build, item 13 of issue 1915, stage D), which
name `strip_bindings`; the suites that name only `wviewer::forget` (`test_ase_plot`,
`test_results_select`, `test_wave_sigbrowser_0312`, `_0315`, `_0318`, `_0319`, `_i11`,
`_sea`); `test_sod_rect_toggle_1907` and `test_wave_markers`, which name `wviewer::undo`.

No `TIMEOUT` in any run; `SUITE_TIMEOUT` was left at its default. `uptime` showed a load
average of about 11 each time I read it (three readings).

## What I could not measure or chose not to do

- A button-1 and a button-3 held together with Alt down: the event matches both
  `<Alt-B1-Motion>` (swallowed since issue 0149) and the new `<Mod1-B3-Motion>`, and I did
  not look at which bind Tk gives it to.
- The rows drive synthetic events (`event generate`). Nobody turned a real wheel or held a
  real Alt key; on the user's Windows X server Alt may not arrive as Mod1. The suite
  prints a `skip:` for the Alt-Shift-wheel rows when Tk does not read Mod1 as Alt; the
  box rows use raw state bits and run either way.
- A burst is told by the wall clock between the end of one step and the start of the
  next. I did not measure how long one zoom step takes on a large result under load; if a
  step takes longer than it takes the user to turn the next notch, queued events still
  join (the next starts right after the last ended), which is the reason the clock is read
  at the end of a step.
- Tabs: the burst's record is per window, the undo stacks are per tab. A step in another
  tab inside the gap joins only if that tab's newest point is the very same value, which I
  did not construct. Not measured.
- Two subwindows, a locked X axis, cursors on, ac and transient strips: the new suite's
  fixture is one subwindow, two dc strips. `test_wave_subwindows` and
  `test_wave_wheel_axis_1910` passed on both arms, which cover the older behaviour there,
  not the new steps.
- One line per notch goes to the action log and its mirror in the CIW pane. A long turn
  of the wheel writes many lines. I did not measure what that looks like in the CIW.
- Shown red on the base build but not separately by mutation: the Y pan's two empty X
  ends (row ZY5 is red on the base build for exactly that line).

## Decisions that are the user's

1. **What a box let go with a modifier does.** Built: the box as drawn whatever is held,
   also when Shift was down from the press on. The viewer then has no reversed-axis
   gesture at all (the engine's Shift box). The other choice: only cure the box begun
   plain, and keep the reversed axis for a box whose press carried Shift.
2. **Which zooms are undo steps.** Built: the three wheel zooms, the Z and Ctrl-z keys,
   View > Zoom In / Zoom Out (they are one piece of code). Not built: the right-button
   box, the axis drags, the middle-button pan, the wheel and arrow pans, View > Fit; after
   one of those `u` still takes back the edit before it, which is the complaint of item 11
   for those gestures. Each needs a line in the log that replays it, and the engine's
   gestures have no command to replay them with; that is why they are not in this stage.
3. **What one undo step of the wheel is.** Built: steps less than 500 ms apart (end of one
   to start of the next) are one step; `wviewer::zoom_gap` holds the figure. Other
   choices: each notch its own step (a long turn then fills the 50-step history and pushes
   the plots out); everything until the pointer moves; another figure.
4. **What the log line says, and how many.** Built: one line per notch, the door's own
   call with its pixel anchor and the word `new` or `join`, so a replay rebuilds the same
   undo points. Other choice: one line per burst that holds the resulting windows; it
   replays the same in a window of any size and keeps the CIW quiet, and needs a new
   command and a line written after the burst has ended.
5. **Whether an X zoom should leave an automatic Y automatic.** Not built, see below.

## New defects (none made by this change)

1. **An X zoom or an X pan of the wheel fixes every automatic Y of the subwindow.**
   `wviewer::wheel_zoom`'s `x` arm and both-axes arm and `wviewer::pan_x` write the Y each
   strip shows into its model (D7). Reproduce: two automatic strips, one Ctrl-Shift-wheel
   step, read `wviewer::layout_for`: `y1` and `y2` of both strips are numbers; load a
   result with larger signals and the strips keep the old Y windows. The same family as
   item 10. It is not a line: without the freeze an automatic Y is fitted again over the
   new X window at the rebuild, so the cure is a rule for the view across a rebuild
   (`wviewer::view_entries`: a Y kept as shown beside an X the model was given).
2. **`CLAUDE.md` of the clone is over its own limit**: `wc -c CLAUDE.md` gives 40087 and
   the file asks for less than 40,000. Not touched by this stage (it is not in
   `git status`).
3. **The spec said a Shift box "inverts to zoom-out".** It never did; corrected in the
   spec in this change. Named here because a document the user may have read said it.

## Time

Started 14:57, receipt closed 15:30 (machine time). Inside the box of 75 minutes.
