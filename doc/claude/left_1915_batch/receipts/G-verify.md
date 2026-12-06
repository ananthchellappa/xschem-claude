# Receipt — crew G, verify: issue 1922 (View > Fit leaves the axes automatic; every zoom of the viewer is an undo step)

Verify agent of crew G, night of 2026-12-06, on `/home/analog/gopw` at `03685bfd0` (the
fix is that commit, Tcl only; the binary is the one built before it). Probes and logs:
`/home/analog/gbs15/G/`, every file of mine prefixed `v_` (`v_fix.tcl`, `v_run.sh`,
`v_rs.sh`, `v_p1.tcl` to `v_p9.tcl`, `v_p4_embedded.tcl`, `v_p5_door.tcl`,
`v_p6_axes.tcl`, `v_mut.py`, `v_mutrun.sh`, `logs/v_*`). Everything that started xschem
went through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private` and
`gated_xschem.sh` or `run_suites.sh`, one process at a time, on a private Xvfb; never
`:0`, `:99` or the user's screen. No product code and no suite was changed in the clone;
this receipt is my only write there. No commit, no full regression, no sub-agent. "Before
the change" was a throwaway copy `/home/analog/gopwx` with `src/wave_viewer.tcl` of
`HEAD~1` checked out inside the copy; the same copy took the guards out by editing that
file. It is removed. Load average 6.8 to 9.6; `free -g` 17 available; `df -h /mnt/c` 184G
free before the copy.

## What holds (measured in the clone, display arm)

The two promises as the user meets them (`v_p1.tcl`, `logs/v_p1.gopw.a.log`). View > Fit
invoked from the menu, over a box on strip 0 and a range set by hand on strip 1: the model
is blank on both strips, both show `0 1 1 2`, one step more. The next run with signals
twice as high shows `0 1 2 4`, half as high `0 1 0.5 1`, a sweep twice as long `0 2 1 3`.
The `f` key after a box: the same three readings. A box, `u`, then a run twice as high:
`0 1 2 4` (the automatic axis came back automatic); `U` after it gives the box's windows.

Given up (`v_p1.tcl` part B): a box ended with Escape before the release, a drag over the
X numbers ended with Escape, a drag over the X numbers let go where it began, a right
drag over the Y numbers brought back to its start: no window moved, depth `0 0`, no line.

Pans (`v_p2.tcl` part C, `v_p9.tcl`): Shift-wheel, the plain wheel, the middle-button
drag and the four arrow keys after a box move the windows, take no point and write no
line. `u` after them takes back the box (the whole wave again, the pans' window with it);
`U` then shows the panned windows, the ones that were on screen at the `u`. A pan, a box,
`u`: the panned window again.

The mix (`v_p1.tcl` part D): two subwindows, three strips. Ctrl-wheel on strip 0, a box
on strip 2, a drag over the X numbers of strip 1, a right drag over the Y numbers of
strip 2, Fit with the first subwindow as the target, Ctrl-Shift-wheel on strip 2: six
steps, each changed something. Six `u` and six `U` each land on the windows and the model
of every strip as they stood (`11` six times each way). Three `u`, then a new box: depth
`4 0`, `U` answers nothing and moves nothing, `u` takes that box alone, and the three
earlier steps still walk back one at a time.

The replay (`v_p1.tcl` part E): the eight lines the mix handed `wviewer::log_action`
(two of them `wviewer::set_target_strip`), run again from the same start: no error, the
same windows and model, depth `6 0`, and six `u` after it show what six `u` after the
session showed.

What the fix agent left undriven, driven here. Cursors on (`v_p2.tcl` part G): a box with
cursor A on is one step, the cursor stays where it was through `u` and `U`; a left drag
of the cursor moves it, moves no window and takes no step. Shared X off and on
(`v_p2.tcl` part F): a box, a drag over the X numbers, Fit; three `u`, three `U`, and the
replay end on the same state in both settings. "A locked X axis": the viewer has no lock
of its own; in both settings of Shared X the engine moved the X of both strips of the
subwindow together, and that is what the lines name. Tabs (`v_p2.tcl` part T): each tab
has its own history; a box in tab 1 and a box in tab 2 are taken back and given again
each in its own tab after switching. Transient and ac strips (`v_p3.tcl`): a box, a drag
over the X numbers, a right drag over the Y numbers and Fit are four steps, four `u` and
four `U` exact, the replay exact, and after Fit the runs twice and half as high are shown
whole. The middle-button pan: above.

Stage B's cure beside this stage (`v_p9.tcl`): a box let go with Shift or with Alt down
is one step and one line with ordered ends.

A saved session (`v_p8.tcl`): two subwindows, a range set by hand in each; Fit on the
first. The snapshot holds no range for the two fitted strips and the stored one for the
third. Closed and restored onto a result twice as high: the fitted strips are automatic
and show `0 1 2 4`, the third its stored range, depth `0 0`; a run half as high after it
is fitted. A snapshot taken after `u` of that Fit holds the hand-set range again.

A graph embedded in a schematic (`v_p4_embedded.tcl`, with an action log,
`--logdir`): a box, a left drag over the X numbers, a left and a right drag over the Y
numbers and the `f` key, on the commit before and on the clone. The `V:` lines, the
windows and the lines the log file gained are identical (`logs/v_p4_embedded.diff`,
empty); the file holds the engine's two `xschem graph_axis_zoom` lines in both; no proc
of the viewer was called from the schematic canvas.

Guards taken out by editing the file in the copy (`v_mut.py`, `v_mutrun.sh`, the new
suite on the display arm with `--logdir`; unbroken it is ALL PASS, 93 checks). The five
of the fix agent's list I spot-checked turn the rows it named red: `fit` reading the fit
back instead of blanking: FF1 to FF6, FF9 to FF11, FU12, FU13, FU15. The release of an
axis drag not inside `wviewer::unlogged`: FL8, FL9. `zoom_note` not ending the burst:
FD5. `fit` not giving the point back: FU16, FU16b, FU17, FU18. `zoom_wins_ok` without the
inf and nan test: FP7, FD8, FD8b.

The quiz questions `wv-zoom-undo` and `wv-fit-auto` are true as measured, with the limit
of finding 8 for a tab that is not on screen. The spec paragraphs "Every zoom is a step"
and "After Fit the axes are automatic" are true as measured except three sentences:
"an end that is no finite number" is refused (finding 1), a replayed session "ends on the
same windows, the same model and the same undo depth" (finding 2), and it "writes nothing
... for a window that is shown already" (finding 6).

## Suites run by me, in the clone

Through `run_suites.sh`, default `SUITE_TIMEOUT`, no `TIMEOUT` (`logs/v_rs.*.log`). The
four suites the task names were not run by the fix agent after its last edit; I ran them
and the new suite on both arms.

- display arm: `test_wave_fit_zoom_undo_1922` PASS 91 (FL8 and FL9 skipped, no action
  log), `test_wave_zoom_steps_1917` PASS 124, `test_wave_undo_view_1781` PASS 50,
  `test_wave_axis_zoom` PASS 371, `test_ase_plot_difference_1727` PASS 209,
  `test_wave_grid` PASS 762, `test_wave_viewer` PASS 535, `test_wave_modes` PASS 489,
  `test_startup_quiz` PASS 410.
- display arm with `--logdir`: `test_wave_fit_zoom_undo_1922` PASS 93,
  `test_wave_axis_zoom` PASS 371.
- no display: `test_wave_fit_zoom_undo_1922` PASS 19, `test_wave_zoom_steps_1917` PASS
  19, `test_wave_undo_view_1781` PASS 8, `test_wave_axis_zoom` PASS 200,
  `test_ase_plot_difference_1727` PASS 53, `test_startup_quiz` PASS 325,
  `test_issue_stamp` PASS 102.

The counts are the fix agent's. Not rerun: `test_wave_trace_menu`,
`test_wave_subwindows`, `test_wave_split_strip`, `test_wave_drag_preview`,
`test_wave_axis_menu`, `test_wave_sigbrowser`, `test_wave_wheel_axis_1910`,
`test_wave_sigbrowser_keys`, `test_suite_watchdog_1403`, `test_no_untitled_litter` (the
fix agent ran them before its last small change, which touched `wviewer::zoom_wins_ok`
alone, a proc only `wviewer::zoom_to` calls) and `test_wave_markers` (issue 1488).

## Findings

1. **should — `wviewer::zoom_to` lets through an end that is not finite, and xschem
   stalls.** `wviewer::zoom_wins_ok` looks for the letters `inf` and `nan` in the text
   and never at the value. Tcl reads `1e400` as a double (`string is double -strict
   1e400` is 1, `1e400 == Inf` is 1; `v_isdouble.tcl`). `wviewer::zoom_to <token> {0 {x1
   0 x2 1e400}}` is not refused, the window goes onto the rect and the call never comes
   back: ended by the outer `timeout` after 70 s, rc 124
   (`VMODE=typed VCASE='0 {x1 0 x2 1e400}' v_run.sh clone v_p5_door.tcl typed_1e400 70`,
   `logs/v_p5_door.gopw.typed_1e400.log`). The issue file and the spec say such an end
   is refused before anything is written. Rows FP7 and FD8 hand the door the words `inf`
   and `nan` only. The command is new with this stage and typable.
2. **should — the line the viewer writes for a deep box zoom is refused by its own
   replay.** Five right-button boxes of 12 pixels inside each other (`v_p7.tcl` part 3,
   `logs/v_p7.gopw.a.log`): the rect keeps eight figures, so after the fifth the strip
   reads `x1 0.25296327 x2 0.25296327`. That box is a step (depth `5 0`) and its line is
   `wviewer::zoom_to ... {0 {x1 0.25296327 x2 0.25296327} 1 {...}}`.
   `wviewer::zoom_wins_ok` answers 0 for that line (two ends the same number, the check
   that went in last). Replayed from the same start the five lines answer `1 1 1 1 0`: depth `4 0`
   against the session's `5 0`, other windows, and nothing is said. The promise "a
   replayed session ends on the same windows, model and undo depth" does not hold for a
   zoom this deep, which five boxes reach. It is short of a blocker because every
   shallower session I replayed was exact.
3. **should — two guards no row holds: the fold in `wviewer::zoom_note` and in
   `wviewer::fit`.** With `wviewer::capture_live_view_state` taken out of either
   (`v_mut.py U5_note_capture`, `U6_fit_capture`) the suite is ALL PASS, 93 checks
   (`logs/v_mut.U5_note_capture.log`, `logs/v_mut.U6_fit_capture.log`). The product is
   broken without them (`v_p7.tcl` part 1 in the copy with both out,
   `logs/v_p7.gopwx.nofold.log`): a trace made bold by a click (the rect holds
   `hilight_wave`, the model not yet), a box, `u`: the trace is no longer bold; the same
   after Fit and `u`. In the clone it stays bold (`logs/v_p7.gopw.a.log`). Row ZU6 of
   `test_wave_zoom_steps_1917` holds this for the wheel step only.
4. **should — `wviewer::zoom_to` says nothing when it refuses.** Seventeen typed calls
   that answered 0 (`VMODE=typed2`, `logs/v_p5_door.gopw.typed2.log`): a strip the
   viewer does not have, a strip deleted since the line was logged, the token of no
   window, equal ends, text where a number belongs, a blank end, one end of an axis, an
   unknown axis, `inf`, `NaN`, a list that does not parse. Each answers 0; `ciw_echo`,
   `wviewer::echo` and `ase::echo` were recorded and none was called. The user's rule is
   that a message names the cure; `wviewer::undo` and `wviewer::set_target_strip` speak
   when they have no window. A replayed log that meets a refused line diverges without a
   word (finding 2). A wrong number of arguments gives Tcl's own error.
5. **note, the user's decision — reversed ends are taken as typed.** `wviewer::zoom_to
   <token> {0 {x1 0.8 x2 0.2}}` answers 1, is a step, and strip 0 reads `0.8 0.2` while
   strip 1 of the same subwindow stays at `0 1`. The engine's own gestures order the ends
   (stage B cured a reversed box) and move the X of every strip of a subwindow together;
   the typed command does neither. `u` takes it back. Same probe.
6. **note — a window "shown already" is still written when it is spelled another way.**
   `{0 {x1 0x0 x2 0x1}}` on a strip showing `0 1` answers 0, takes no step, and the rect
   then reads `0x0 0x1`. `{0 {x1 { 0.25} x2 {0.75 }}}` is accepted and the blanks go
   onto the rect with the numbers. Both redraw; cosmetic as far as measured. Same probe.
7. **note, a defect to file (not of this change) — the door a user reaches by hand to
   the stall of `g_p2_nan.tcl` is the Axes dialog.** `wviewer::axes_ok` takes any text
   Tcl reads as a double. Graph > Axes..., X min `0`, X max `inf`, OK: the call never
   comes back, in the clone and on the commit before alike, rc 124 after 70 s each
   (`VCASE=inf v_run.sh clone|copy v_p6_axes.tcl`, `logs/v_p6_axes.gopw.inf.log`,
   `logs/v_p6_axes.gopwx.inf_old.log`). With X max alone typed nothing stalls (an axis
   with one blank end is automatic). `wviewer::apply_range <token> 0 0 1e400 {} {}`
   stalls on the commit before as well (`logs/v_p5_door.gopwx.range_1e400_old.log`). The
   engine's own gestures wrote no such window in anything I drove (`v_p5_door.tcl`, modes
   `zerow`, `outside`, `logx0`, `logy0`, `onepoint`, every redraw returned): a box of no
   width, of no height, of one pixel; a drag over the X numbers of one and of six
   pixels; a box, a drag over the X numbers and both drags over the Y numbers let go far
   outside the window; log X on a sweep that starts at 0 (`-1 0`); log Y on signals that
   are 0 (`-35 -34`); a wave of one point (`0 10e-6 0 0.01`, then a box and a drag).
8. **note, the user's decision — a tab that is not on screen when the next run arrives
   keeps its old windows.** Fit on tab 2, switch to tab 1, a run twice as high arrives
   (tab 1 shows `0 1 2 4`), back on tab 2: `0 1 1 2`, model automatic. The control, a
   tab never fitted and never zoomed, does the same (`v_p3.tcl` rows TC0 to TC5,
   `logs/v_p3.gopw.a.log`): a tab's windows are put back as they were when it was left
   (`wviewer::tab_view_apply`). So "the next run is fitted by itself" is true of the tab
   on screen; not of this change.
9. **note — pieces of `wviewer::zoom_to` and one condition no row sees.** The suite is
   ALL PASS with `wviewer::zoom_to`'s redraw out (`U3_zoomto_redraw`), with its readout
   refresh out (`U7_zoomto_readout`), with its `wviewer::unlogged` bracket out
   (`U1_zoomto_unlogged`), and with `wviewer::axis_grabbed` replaced by "always" in
   `wviewer::strip_drag_release` (`U2_axis_grabbed`); logs `logs/v_mut.U*.log`. The rows
   read the rects, not the pixels. The bracket is inert as measured: a setprop on a
   strip outside it adds no line to the log file (`v_p7.tcl` part 2). I did not measure
   whether the screen goes stale without the redraw, nor what the user loses with the
   fourth.

## Not measured

Two viewer windows open at once with gestures interleaved. Real X events (no `xdotool`
on this machine; every gesture is `event generate` on a private display). Nothing was
looked at as pixels. A box and a drag replayed on a log X axis (log X was driven only in
the door probe: a box there is a step and its window finite). A gesture while the
viewer's context cannot be had. What the rest of a replay does after a refused line in a
viewer with another number of strips. The suites listed above as not rerun.

## Decisions that are the user's

The five in the fix agent's receipt stand as described there; I measured what each says.
New: reversed ends in a typed `wviewer::zoom_to` (refuse, order, or take as typed;
finding 5). A tab not on screen when a run arrives (keep its windows as today, or fit its
automatic axes when it is selected; finding 8).

## Faults of my own probes, cured

`v_p1.tcl` part C read "no step" for a box that never happened: the right drag brought
back to its start in part B is a right click, its menu was posted and took the next
press. Redone in `v_p2.tcl` with the menu replaced by a recorder. The first cut of
`v_p4_embedded.tcl` pressed on the rect's edge and selected the rect; the pixel is now
the middle one of those the engine names, and both trees were run again. The first run of
mode `typed2` ended at its timeout on the `1e400` case (finding 1); that case is now its
own run and the mode was run again. The first cut of `v_p6_axes.tcl` typed X max alone.

Five emergency-save folders in `/tmp` were made by runs of mine that their `timeout`
ended; each is removed by the path its log names, and none newer than my start is left.

## State at the end

`git status --short` in the clone: this receipt and the untracked `CREW_BRIEF.md`.
`git status --short --ignored | /usr/bin/grep '~'`: nothing. `/home/analog/gopwx` is
gone. Started 00:14, closed 00:42 (machine time).
