# Receipt — crew B, verify: issue 1917 (items 9, 10 and 11 of issue 1915)

Verify agent of crew B, 2026-12-05, on the uncommitted work of the fix agent in
`/home/analog/gopw` (`git diff --stat`: seven files, 323 insertions, 26 deletions, the same
at my start and at my end; no C). Base build `/home/analog/gb15`, run and never edited.
My only write in the clone is this file. Probes and logs: `/home/analog/gbs15/B/`, every
file of mine prefixed `v_` (`v_fix.tcl` is the common fixture, `v_run.sh` the runner,
`logs/v_*.log` the outputs). Everything that ran xschem went through
`nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private` and `gated_xschem.sh` or
`run_suites.sh`, one at a time, never on `:0`, `:99` or the user's screen. One command of
two suite sets ran past the tool's three minutes and was finished in the background by the
harness; nothing else ran beside it. No sub-agent, no commit, no full regression. Load
average 7.6 to 11.7 at my readings. Started 15:31, receipt closed 15:56 (machine time).

## Result in one paragraph

No blocker. The three promises of the stage hold on every path I could drive: items 9, 10
and 11 are red on the base build and gone in the clone, the new undo steps behave in every
order I tried, the suite does not depend on the machine's speed, and a graph embedded in a
schematic is byte for byte as on the base build. Two findings are graded should (the fix
agent's defect 1, confirmed through the load a run uses; and a guard no row holds), the
rest are notes, most of them measurements for the decisions that are the user's.

## Items 9, 10, 11 on the base build and in the clone

`v_p1_items.tcl` (logs `v_p1_items.gb15.t1.log`, `v_p1_items.gopw.t1.log`), the suite's
fixture (two dc strips, one subwindow), events made with `event generate` on the viewer's
canvas.

Item 9. A right-button box of 200 by 80 pixels. Base build: let go with Shift down, and
with Shift held from the press, the window is written larger end first on X and Y
(`0.457 0.250`); let go with Alt down, with Alt pressed during the drag only, with
Alt-Shift, no zoom at all; Shift pressed during the drag only and Ctrl at the release are
the plain box. Clone: all ten variants give the plain box, byte for byte.
`v_p9_keys_in_drag.tcl` repeats it with the key events a keyboard sends (KeyPress and
KeyRelease of Shift_L, Alt_L, Control_L and Super_L inside the drag, released before or
after the button): base red for Shift at the release, Alt and Super; clone the plain box
eight times, `ui_state` 0 after each, and a plain box after an Alt box is the plain box.

Item 10. Two strips on automatic range, one Alt-Shift-wheel step on strip 1, and the same
by Ctrl-wheel over the Y numbers. Base: the model of strip 0 becomes `0 1 1 2` and strip
1's X `0 1`. Clone: strip 0 stays `{} {} {} {}`, strip 1 keeps X blank and holds its Y.
What the next run shows was read twice: through the suite's seam (`xschem raw new` and a
bare `wviewer::regenerate`) and through the load a run uses, `wviewer::attach_raw` on a
result file written again (`v_p8_real_newrun.tcl`, a dc file with a sweep to 2 and signals
to 3). Both agree. Base: neither strip follows (both stay on X 0..1, strip 0 on Y 1..2).
Clone: strip 0 shows `0 2 1 3`, strip 1 shows X `0 2` and the Y it was zoomed to. The Y
pan (plain wheel) the same: base keeps strip 1 on X 0..1, clone follows.

Item 11. One strip added (an undo point), one Ctrl-Shift-wheel step, `u`. Base: depth
`1 0` after the step, no log line, `u` removes the strip (three strips become two). Clone:
depth `2 0`, one line `wviewer::zoom_step <token> up 1 348 388 x new`, `u` gives the
windows back and leaves three strips, depth `1 1`.

## The undo steps, attacked (clone)

`v_p2_undo.tcl`, `v_p10_undo_across_run.tcl`, `v_p4_uncovered.tcl`. All as the issue file
says; nothing of the plot history is lost in any order.

- Zoom, `u`, `U`, `u`, a new zoom: depths `1 0`, `0 1`, `1 0`, `0 1`, `1 0`; `U` after the
  new zoom answers nothing and moves nothing.
- A zoom between two plots (plots made as a Direct Plot makes them,
  `wviewer::plot_undo_open` and `plot_undo_close`): plot, a burst of two notches, a second
  plot INSIDE the gap of the burst, one more notch inside the gap. Four points (the notch
  after the plot is its own). Four `u` take back the notch, the second plot, the burst,
  the first plot, in that order, each to the windows recorded at that moment; four `U`
  give all four again. Plot then zoom then `u`: the zoom goes first, the plot stays.
- Zoom, then a strip deleted (`wviewer::delete_items`), `u`, `u`, `U`, `U`: the strip comes
  back with the zoom, then the zoom goes, and back again.
- A Y step on the last strip, the strip deleted inside the gap, a logged `join` step
  aimed at the strip that is gone: answers 0, no point, no line; two `u` bring the strip
  and then its range back.
- Two subwindows: a Y step in subwindow 2 and one on strip 0 of subwindow 1 leave every
  other strip automatic; the key `u` with the pointer over subwindow 2 takes back the
  step made in subwindow 1 (the last one) and subwindow 2 keeps its own.
- The saved session (`wviewer::snapshot`): after one Y step it holds that strip's Y and
  nothing else; after `u` every range is blank again; the history is not in it. Save,
  close, `wviewer::restore`: same model, same windows, depth `0 0`, the burst word is
  `new`, and a zoom and `u` work in the restored window.
- `wviewer::forget` (through `wviewer::close`): `zoomstep` and `undo_hist` of the token are
  gone.
- Across the next run (real load) and across `wviewer::reload`: the two zoom points of a
  box, an X step and a Y step survive; `u`, `u`, `U`, `U` walk them, with the box's
  windows (which only the engine knew) back at the second `u`.
- The xschem option `tabbed_interface` 1 and 0: `v_p1_items` and `v_p2_undo` print the
  same lines as with the default (logs `*.tab1.log`, `*.tab0.log`). The viewer's own
  tabs: a step in tab 2 inside the gap of tab 1's burst is a point of tab 2's stack;
  `u` there; back in tab 1 its point is still there and a step is a new point.
- X shared and not shared, a transient and an ac result: the Y step writes one strip's Y,
  the X step is one point, three `u` give every range back as automatic.
- Cursors on: a wheel step and `u` leave cursor A where it was. A cursor drag with a
  Ctrl-Shift-wheel step in the middle of it: the cursor stays grabbed, goes on moving,
  is free after the release; the step is one undo point; `u` gives the windows back and
  leaves the cursor where it was dropped.
- The wheel turned while a right-button box is under way, the box let go with Shift
  down: base ends with a reversed window and no undo point, clone with the box as drawn
  and one point.
- Both buttons held with Alt (what the fix agent left open): see note 5.

## The burst rule and the suite under load

Every row sets the clock by hand: the suite renames `wviewer::zoom_clock`, puts a proc that
returns `::zclock` in its place and steps it with `tick`. No row waits for a burst or a
rest; the only waits are the bounded loops of `viewer_ready` and `ctx`. Three runs on the
display arm through `run_suites.sh`, one after another, load average 7.6 to 10:
ALL PASS, 107 checks, three times (`logs/v_rs_new_disp1.log` to `3`); without a display
18 checks and one `skip:` line. No row moved.

With the real clock (`v_p3_log.tcl`): forty notches as fast as the events come take
435 ms (11 ms a notch), write forty lines and one undo point; a real rest of 650 ms and a
notch is a second point; a real rest of 200 ms and a notch joins.

## The action log

`v_p3_log.tcl`, twice: `VMODE=record` plays a session and keeps what the viewer handed
`wviewer::log_action`; `VMODE=replay` runs those lines in a fresh xschem and a fresh
viewer (logs `v_p3_log.gopw.rec.log`, `.rep.log`). Session: three notches of
Ctrl-Shift-wheel on strip 0, two of Alt-Shift-wheel on strip 1, one Ctrl-wheel out, an
undo. Seven lines (`new join join new join new`, then `wviewer::undo`). The replay, all in
one instant: no error, the same windows, the same model, depth `2 1` on both sides.
Then a right-button box and one more notch: the box writes no line, the notch one. The
replay ends on depth `3 0` as the session did, and on other windows (X
`0.147 0.557` against `0.255 0.340`): the box is not in the log, and the notch after it
is anchored at a pixel. With the real log switched on (`--logdir`,
`logs/v_actionlog/Xschem.log`): 49 of the 66 lines of that session are `wviewer::zoom_step`
lines, forty of them from the one long turn.

## A graph embedded in a schematic

`v_p6_embedded.tcl`: a graph rect in the main window's schematic, events on `.drw`, on both
builds. The plain box is written smaller end first, the box let go with Shift is
REVERSED (`0.597 0.289`, `2.02 0.98`), the box with Alt is dropped, the five wheel chords
give the windows they gave. `diff` of the two logs without the build name: identical,
the sixteen binds of `.drw` included. An execution trace on thirteen procs of the stage
(`btn3_filter`, `btn3_motion`, `zoom_step`, `zoom_burst`, `zoom_clock`, `wheel`,
`wheel_zoom`, `graph_zoom`, `wheel_bind`, `history_step`, `apply_range`, `pan_x`,
`strip_bindings`) counted no call while the schematic canvas was driven. By reading: every
caller of those procs is in `src/wave_viewer.tcl`, the binds are put on the viewer's own
canvas by `wviewer::strip_bindings`, and no C changed.

## Breaks made on purpose

In a throwaway copy `/home/analog/gopwx` (`df -h /mnt/c` 184G free and `free -g` 16
available before it; removed when done), one edit of `src/wave_viewer.tcl` at a time
(`v_mut.py`), the suite run through `run_suites.sh` there (`v_mutrun.sh`,
`logs/v_mut.*.log`), the file restored and compared after the last.

Three of the fix agent's nineteen, and a fourth: its M3 (Shift left in the release): ZB1
fifteen rows, ZB2 two, ZB3 one. M16 (the other strips not skipped): ZY1, ZY2, ZY4. M13
(`u` and `U` do not end the burst): ZU2. M18 (no fold before the point): ZU6. Each as its
receipt says.

Mine. V2 (`wviewer::graph_zoom` always `new`): ZP9, ZP10. V3 (the burst's clock not
refreshed by a joined step): ZP3 to ZP10. V4 (the Ctrl-wheel arm always `new`): ZP3 to ZP10. V7 (the Alt-Shift arm
always `new`): ZP2 to ZP10. V5 (a `break` on the Alt motion bind): ZB2. **V1 (`wviewer::zoom_clock` answering
`clock seconds`): ALL PASS on both arms.** V6 (`$T == 5` taken out of the release test in
`wviewer::btn3_filter`, so the press is handed on without Shift too): ALL PASS.

## Findings

1. **should — the fix agent's defect 1, confirmed on both builds and through the load a
   run uses.** One X step of the wheel (Ctrl-Shift-wheel, Ctrl-wheel in the plot) or one X
   pan (Shift-wheel) on two automatic strips writes the Y each strip shows into its
   model (`1 2` on both). Nothing moves on screen. After the next run, with the same sweep
   and signals twice as high (2 to 4), both strips still show Y 1 to 2: two empty plots.
   Same on the base build. In the clone `u` takes the zoom back and both ranges are
   automatic again; the pan is no undo step, so `u` answers nothing and the strips stay
   fixed. It is the X side of item 10, and it reaches the user the same way (unseen until
   the next run). The fix agent's reason for leaving it (an automatic Y would be fitted
   over the new X window at the rebuild) is real: note 4 shows that fit happening.
   Probes `v_p5_defect1.tcl`, `v_p8_real_newrun.tcl`.
2. **should — no row runs the real clock of a burst.** The suite replaces
   `wviewer::zoom_clock` before its first row and never calls the real one, and the quiz
   proof does not name it. With the proc answering seconds, every step within 500 seconds
   would join, and the suite stays green on both arms (mutation V1). A row that reads the
   real proc against `clock milliseconds` needs no quiet machine. `v_mut.py` V1,
   `logs/v_mut.V1.log`, `logs/v_mut.V1.nogui.log`.
3. **note — what the log replays** (for the user's decisions 2 and 4 of the fix receipt).
   Wheel zooms and an undo replay exactly in a fresh viewer. A session with a right-button
   box replays to another view, with the same number of undo points. Forty notches are
   forty lines. `v_p3_log.tcl`.
4. **note — two more ways an automatic range is lost, both on the base build too.**
   View > Fit writes four numbers into the model of every strip (`0 1 2 4`), so after Fit
   no axis is automatic. And: a box zoom on strip 1, a Y pan there, the next run: strip
   0's Y goes from `1 2` to `1.3 1.5` (fitted over the box's X window) though nobody
   touched it. `v_p5_defect1.tcl`, `v_p8_real_newrun.tcl` (lines `box-then-ypan`).
5. **note — both buttons held with Alt.** Tk hands a motion that carries Alt, button 1 and
   button 3 to `<Alt-B1-Motion>` (swallowed since issue 0149), not to
   `wviewer::btn3_motion`, in either order of the presses; the two sequences are equally
   specific and Tk breaks the tie. The box stands still during that motion and is not
   ended. Button 1 first: base no zoom, clone the box at the release. Button 1 pressed
   during the box: no zoom on either build (the press ends the box). `v_p4_uncovered.tcl`,
   lines S6a and S6b.
6. **note — `u` after a gesture that is no step** (decision 2). A wheel step, then a box,
   then `u`: both go. An X pan, then `u`: it answers nothing when the pan was the first
   thing done (my probe); with an edit before it that edit goes (the fix agent's
   `p_before.tcl`). `v_p4_uncovered.tcl` line S3b, `v_p5_defect1.tcl`.
7. **note — two small things about rows.** The `$T == 5` test of the release in
   `wviewer::btn3_filter` is held by no row (mutation V6); the engine's press arms for
   button 3 do not read Shift, so nothing visible hangs on it today. Row ZY3 loads its
   "result with a longer sweep" through a bare `wviewer::regenerate`, not through
   `wviewer::attach_raw`; the answer is the same through the real load (`v_p8`), so the
   row is right, by the weaker seam.

## Suites

All through `run_suites.sh` in the clone, default `SUITE_TIMEOUT`, no `TIMEOUT`.

`test_wave_zoom_steps_1917`: display arm PASS 107, three times; without a display PASS 18,
one `skip:`.

The eleven the fix agent did not repeat after its last change, display arm then without a
display (`logs/v_rs_eleven_disp.log`, `v_rs_eleven_nogui.log`), all PASS:
`test_wave_axis_menu` 69 and 29, `test_wave_sigbrowser` 373 and 154,
`test_wave_cursor_crossdb` 93 and 93, `test_wave_add_graph_undo` 32 and 22,
`test_wave_clear_all` 76 and 3, `test_wave_empty_strips` 98 and 28, `test_wave_hilight`
196 and 139, `test_wave_tabs` 174 and 56, `test_wave_modes` 489 and 212,
`test_wave_split_strip` 223 and 80, `test_ase_replace_keeps_1765` 274 and 78.

The suites that name a changed proc, display arm (`logs/v_rs_named_disp.log`), all PASS:
`test_wave_grid` 762, `test_wave_wheel_axis_1910` 137, `test_wave_axis_zoom` 370,
`test_wave_subwindows` 609, `test_wave_viewer` 536, `test_wave_trace_menu` 407,
`test_wave_undo_view_1781` 50, `test_wave_overlay_latest_1780` 801, `test_startup_quiz`
406, `test_issue_stamp` 102. Without a display (`logs/v_rs_more_nogui.log`), all PASS:
`test_wave_grid` 508, `test_wave_wheel_axis_1910` 18 (one `skip:`), `test_wave_viewer` 59,
`test_wave_trace_menu` 71, `test_startup_quiz` 321, `test_issue_stamp` 102,
`test_suite_watchdog_1403` 40, and (`logs/v_rs_four_nogui.log`) `test_wave_axis_zoom` 200,
`test_wave_subwindows` 302, `test_wave_undo_view_1781` 8, `test_wave_overlay_latest_1780`
167.

`test_wave_snap` names `wviewer::wheel` and was in neither of the fix agent's sets: PASS
106 on the display, 64 without. Also `test_wave_reload_1766` PASS 43 and
`test_wave_drag_preview` PASS 94 on the display.

## Not measured, and why

- Real X events. `xdotool` and `xte` are not installed, so no real key or button reached
  the private display; the closest is `event generate` with the key events added
  (`v_p9`). Nobody held a real Alt key on the user's Windows X server in this stage.
- `test_wave_markers` (issue 1488) and `test_wave_sigbrowser_keys` (stage D): not run.
- A plot that removes a strip: I deleted the strip with `wviewer::delete_items`; a Direct
  Plot from a schematic that replaces strips was not driven.
- A zoom step on a large result under load (how long one step takes on the user's
  benches): not measured; the fixture's step is 11 ms.
- The spec text and the quiz question were read, not attacked beyond
  `test_startup_quiz` (the explanation is 307 characters, the topic has two questions).

## Decisions that are the user's

None new. Findings 3 and 6 are measurements for decisions 2 and 4 of the fix receipt, and
finding 1 for its decision 5.

## New defects

Finding 4 (two, both on the base build as well; reproductions in the probes named there).
The clone holds no `~` file and nothing outside this receipt was written in it; nothing
was written in the base tree (its two `~` files date from 01:50).
