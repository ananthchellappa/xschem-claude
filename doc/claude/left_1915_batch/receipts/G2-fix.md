# Receipt — crew G, close: issue 1922 (View > Fit leaves the axes automatic; every zoom of the viewer is an undo step)

Close agent of crew G, night of 2026-12-06, in `/home/analog/gopw` on top of `03685bfd0`.
Probes and logs: `/home/analog/gbs15/G/`, every file of mine prefixed `c_` (`c_run.sh`,
`c_rs.sh`, `c_rsx.sh`, `c_mut.py`, `c_mutrun.sh`, `c_again.sh`, `c_edit1.py`, `c_edit2.py`,
`c_suite1.py` to `c_suite3.py`, `c_docs1.py`, `c_docs2.py`, `c_p1.tcl`, `c_p2.tcl`,
`c_list.txt`, `logs/c_*`; the driver-shaped runs are the fix agent's `g_t1.sh` with tags
`ch1`, `cd1`, `ch2`, `cd2`). Everything that started xschem went through
`nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private` and `gated_xschem.sh` or
`run_suites.sh` (the driver-shaped display runs on a private `xvfb-run -n 390`), one
process at a time; never `:0`, `:99` or the user's screen. No C was changed, nothing was
built. Nothing is committed. The full regression was not run. No sub-agent. Load average
6.5 to 11.4; `free -g` 17 to 18 available; `df -h /mnt/c` 184G free before the copy. The
throwaway copy `/home/analog/gopwx` was made once and is removed.

## What I changed

`src/wave_viewer.tcl` only (the engine's redraw is not touched).

- `wviewer::finite_num` (new, pure): 1 for ONE finite decimal number and nothing else.
  Digits, at most one point, an optional exponent and sign; refused are a value that
  overflows (`1e400`), `inf` and `nan` in any spelling, hex, binary and octal spellings,
  a whole number with a leading zero (`010` is 8 to Tcl 8.6 and 10 to the engine), blanks
  around a number, a unit letter. `wviewer::num_cure` (new): the words every message
  about such a value ends on.
- `wviewer::zoom_wins_why` (new, pure): nothing for whole windows, else one sentence that
  says what is wrong and what to type. `wviewer::zoom_wins_ok` is now that proc's answer
  as 0 or 1; it asks `wviewer::finite_num` where it looked for the letters inf and nan.
- `wviewer::zoom_wins_order` (new, pure): the two ends of every axis the smaller first.
  `wviewer::zoom_wins_flat` (new, pure): windows with an axis of no width.
  `wviewer::zoom_wins_shown` (new, pure): windows the view shows already, number for
  number.
- `wviewer::zoom_to`: says why when it refuses (`wviewer::echo`, tag `error`), for the
  token of no open viewer, a view that cannot be read, windows that are not whole, and a
  write the bracket refused; orders two ends typed the larger first; writes nothing when
  every window named is shown already; its `wviewer::unlogged` bracket is gone (it
  guarded nothing; see "Guards" below).
- `wviewer::zoom_note`: a zoom that ended on a window of no width (or on an end that is
  not finite) is taken back: the windows the gesture moved are written back as they were
  before it, the picture is drawn again, one sentence is said, no step, no line.
- `wviewer::apply_range`: an end that is not a finite number is refused before the fold,
  the model and the rebuild, with one sentence.
- `wviewer::axes_ok`: each field is checked with `wviewer::finite_num` (it was `string is
  double`); the message names the field by its label, quotes what was typed and says
  what to type; the focus goes to that field. `wviewer::axes_dialog`: the message label
  wraps (`-wraplength 340`). The dialog has an OK and a Cancel and no Apply button, so
  "OK and Apply" of my task is OK alone.
- `wviewer::tab_view_moved` (new, pure) and `wviewer::tab_freeze`: a tab record keeps the
  ends of the axes the engine moved and blanks the rest (item 7).

`tests/headless/test_wave_fit_zoom_undo_1922.tcl`: 35 checks without a display (was 19),
129 on the display arm with one `skip:` line (FL8, FL9, FL12: no action log), 132 with
`--logdir`. New rows: FP8 to FP13, FD8e to FD8h, FD10, a second leg of FD8c and of FP7;
FU27 to FU31, FL10 to FL12, FX1 to FX3, FT0 to FT6. The registration in
`tests/run_regression.tcl` is unchanged.

`doc/claude/specs/waveform_viewer.md` (the log-line bullet, two new bullets, two new
paragraphs, the rows paragraph, the limit about a tab that is not shown, where `f` was
still listed as a gesture that stores an axis as numbers);
`doc/claude/specs/waveform_viewer_tabs.md` (a dated correction under D6);
`doc/claude/issues/1922-...md` (a section "The close pass", rows, limits, Open 3 reworded,
Open 4 added, stamp `open=4`, `stamped=2026-12-06`); `doc/claude/TEST_LESSONS.md` (four
lessons). No quiz question is made wrong: `wv-zoom-undo` and `wv-fit-auto` read true as
they stand and their proofs hold (`test_startup_quiz` green on both arms).

## The seven items

1. **A value that is not finite reaches no graph (should 1, notes 6 and 7).** Measured
   in the clone after the cure, each run under an outer `timeout` and each returned:
   `VMODE=typed VCASE='0 {x1 0 x2 1e400}' v_p5_door.tcl` answers 0, depth `0 0`, the
   redraw returns (`logs/c_v_p5_door.gopw.typed_1e400.log`; the verifier's run of the
   same ended at 70 s, rc 124); `VVIA=range VCASE='0 1e400'` answers 0
   (`...range_1e400.log`); `v_p6_axes.tcl` with `inf` and with `1e400`: the call
   returns, the dialog is still up, the model and the strips are untouched
   (`logs/c_v_p6_axes.gopw.inf.log`, `...1e400.log`). `{0 {x1 0x0 x2 0x1}}` and blanks
   around a number are refused with the rect's text as it was (`...typed2.log`, row
   FL10).
2. **Record and replay agree on a deep box (should 2).** `v_p7.tcl` part 3 in the clone
   (`logs/c_v_p7.gopw.a.log`): boxes 0 to 3 are steps, box 4 takes none (`depth=4
   0->4 0`), the strips still read `0.25296326 0.25296329`, four lines, the last line
   is taken by its own replay, replay answers `1 1 1 1`, the same windows, depth `4 0`
   on both sides. The verifier's forty boxes (`v_p5_door.tcl`, mode `zerow`) now end
   with depth `4 0` and a window with two different ends.
3. **Rows for the fold (should 3).** FU27 (box) and FU28 (Fit over a Y range set by
   hand): a trace made bold on the rect, the zoom, `u`: still bold.
4. **`wviewer::zoom_to` says why (should 4).** `VMODE=typed2` in the clone: each of the
   verifier's seventeen refusals says one sentence; nothing written, no step
   (`logs/c_v_p5_door.gopw.typed2.log`). Rows FD8e, FD8f, FL10, FP9.
5. **Reversed ends (note 5).** `{0 {x1 0.8 x2 0.2}}` answers 1 and strip 0 reads `0.2
   0.8`; nothing is said; the logged line holds the ends in order. Rows FD8h, FL11, FP10.
6. **Guards no row held (note 9).** FD8g holds the redraw and the readout refresh of
   `wviewer::zoom_to` (recorders, both arms). FU29 holds `wviewer::axis_grabbed`: a left
   click in the plot is handed to the engine as it is, a drag over the X numbers inside
   `wviewer::unlogged`, once. The `wviewer::unlogged` bracket of `wviewer::zoom_to` is
   not fenced but removed: the verifier measured that a setprop outside it adds no line
   to the log file, my run of `v_p7.tcl` part 2 with `--logdir` read `log-gained=0`
   again, and row FL12 reads the log file after a typed zoom (one line, the command).
   FL12 is a row about the behaviour, green with and without the bracket; that is why
   the bracket went.
7. **A tab not on screen when a run arrives (note 8), inside its box** (built and
   measured in about ten minutes of work). The stored view of a tab held all four ends
   of every strip, so `wviewer::tab_view_apply` wrote the old windows over the fit of
   the new run. The cure is in what the record keeps (`wviewer::tab_view_moved`, the
   rules of `wviewer::view_entries` for a strip with the traces it was drawn with), not
   in the switch: `wviewer::select_tab` and `wviewer::close_tab` are not changed.
   Verifier's probes after it: `v_p2.tcl` row T12 and `v_p3.tcl` rows TC2 and TC5 now
   read `0 1 2 4` (they read `0 1 1 2`); every other line of both probes is the
   verifier's, word for word. Rows FT0 to FT6 on two tabs: no run (reads as left), a
   run twice as high (the strip Fit left automatic is fitted, the Y range set by hand
   stays 1.2 to 1.6, and the fitted strip is not taken for a zoomed one), a box made
   before the tab was left (stays), a drag over the Y numbers before a run with a sweep
   twice as long (Y stays, X follows).

## Red first

The new rows against the viewer as committed (the copy with `git show
HEAD:src/wave_viewer.tcl` and my suite; `logs/c_x.head_nogui.log`,
`logs/c_x.head_disp.log`). Without a display 16 red of 35: FP7 to FP13, FD8b, FD8c,
FD8e, FD8f, FD8h, FD10. Display arm with `--logdir` 28 red of 132: those and FL10, FL11,
FU30, FU31, FX1, FX2, FT3, FT5. FD8b is red there for a derived reason (the committed
`wviewer::zoom_to` wrote the `1e400` and hex cases of FD8e and took points for them).
Green on the committed viewer, so shown by a break: FD8g, FU27, FU28, FU29; FL12 holds
behaviour both builds have; FT0 to FT2, FT4, FT6 and FX3 are fixture and control rows.

Each guard taken out by itself in the copy (`c_mut.py` writes the clone's WORKING file
with one edit; `c_mutrun.sh`; logs `logs/c_x.mut.*.log`). Unbroken the suite is ALL PASS
in the copy on both arms (35, 132). The rows that turned red:

- U5 `zoom_note` without the fold: FU27. U6 `fit` without the fold: FU28.
- U2 `axis_grabbed` replaced by "always": FU29.
- U3 `zoom_to` without its redraw: FD8g. U7 without its readout refresh: FD8g.
- C1 `finite_num` without the overflow test: FP7, FP8, FP9, FD8e (FD8b, FD8f after it).
- C2 without the leading-zero test: FP7, FP8. C3 with `string is double` in the place
  of the pattern: FP7, FP8, FD8e.
- C4 `apply_range` without the check: FX2. C5 `axes_ok` with `string is double`: FX1.
- C6 `zoom_to` silent about windows that are not whole: FD8e, FL10. C7 silent about a
  closed token: FD8e, FL10. C14 silent when the view cannot be read: FD8f.
- C8 `zoom_to` without the ordering: FD8h, FL11. C9 without the "shown already" test:
  FD8c.
- C10 `zoom_note` without the no-width branch: FD10, FU30, FU31. C11 the branch without
  the write back: FU30, FU31 (FD10 stays green: its recorder stands for the bracket and
  cannot see the script inside; TEST_LESSONS.md). C15 the branch silent: FD10, FU30.
- C12 `tab_freeze` keeping every end: FT3, FT5. C13 `tab_view_moved` without the "Y
  moved, X not" rule: FP13, FT5.

Not shown by a break: the wrap length of the dialog's message label and the focus on
the refused field (no row reads them).

## Suites, last run of each after the last change to the product

Through `run_suites.sh`, default `SUITE_TIMEOUT`, no `TIMEOUT` in any run
(`logs/c_rs.g1_*.log`, `c_rs.h1_disp.log` to `c_rs.h4_*.log`). All PASS.

- display arm: `test_wave_grid` 762, `test_wave_fit_zoom_undo_1922` 129 (one `skip:`),
  `test_wave_zoom_steps_1917` 124, `test_wave_axis_zoom` 371, `test_wave_undo_view_1781`
  50, `test_ase_plot_difference_1727` 209, `test_wave_viewer` 535, `test_wave_axis_menu`
  69, `test_wave_subwindows` 610, `test_wave_tabs` 174, `test_calc_plot` 133,
  `test_startup_quiz` 410, `test_issue_stamp` 102.
- display arm with `--logdir`: `test_wave_fit_zoom_undo_1922` 132, `test_wave_grid` 762.
- no display: `test_wave_grid` 508, `test_wave_fit_zoom_undo_1922` 35 (one `skip:`),
  `test_wave_zoom_steps_1917` 19, `test_wave_axis_zoom` 200, `test_wave_undo_view_1781`
  8, `test_ase_plot_difference_1727` 53, `test_wave_viewer` 59, `test_wave_axis_menu` 29,
  `test_wave_subwindows` 302, `test_wave_tabs` 56, `test_wave_snap` 64,
  `test_wave_overlay_latest_1780` 167, `test_wave_wheel_axis_1910` 18,
  `test_ase_replace_keeps_1765` 78, `test_wave_expr_reattach_1734` 35,
  `test_wave_sigbrowser` 154, `test_wave_sigsearch` 146, `test_wave_modes` 212,
  `test_startup_quiz` 325, `test_issue_stamp` 102. `test_calc_plot` skips itself there.

Run before the last change to the product, which was the wording of one message and one
comment in `wviewer::zoom_note` (`logs/c_rs.f2_disp.log`, `c_rs.f5_logdir.log`), all
PASS, not repeated after it. Display arm: `test_wave_overlay_latest_1780` 801,
`test_wave_snap` 106, `test_wave_wheel_axis_1910` 137, `test_ase_replace_keeps_1765`
274, `test_wave_expr_reattach_1734` 76, `test_wave_sigbrowser` 373,
`test_wave_sigsearch` 250, `test_wave_modes` 489. With `--logdir`: `test_wave_tabs` 176,
`test_wave_axis_zoom` 371, `test_wave_zoom_steps_1917` 124, `test_wave_undo_view_1781`
50, `test_wave_viewer` 538, `test_wave_subwindows` 610.

Driver-shaped (`g_t1.sh`, the list `/home/analog/gbs15/G/c_list.txt` by its absolute
path; `g_t1_ch2.txt`, `g_t1_cd2.txt`, after the last change): `T1-PASS` each.
`test_wave_fit_zoom_undo_1922` 35 checks with one skip without a display, 132 with none
on the display (that arm has an action log). `test_wave_tabs` 56 and 176.
`test_no_untitled_litter` after them: 19 checks with three `skip:` lines of its own
without a display (children that need X), 22 on the display. The tree gained nothing but
the ignored `tests/headless/results/test_statusmsg_hold_0248.log` that the litter case
itself writes (crews D and E saw the same).

The verifier's probes again in the clone (`c_again.sh`; each log compared with the
verifier's own, `^V:` lines): `v_p1`, `v_p8`, `v_p9` and `v_p5_door` modes `outside`,
`logx0`, `logy0`, `onepoint` identical; `v_p2` and `v_p3` differ in the three tab rows
of item 7; mode `zerow` in the two lines of the forty boxes (item 2); `typed2`, `typed`
and `v_p6_axes` as items 1, 4 and 5 say; `v_p7` as items 2 and 3 say.

A graph embedded in a schematic: `v_p4_embedded.tcl` with an action log in the changed
clone against the verifier's log of the clone (`logs/c_v_p4_embedded.diff`): empty.

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
`git status --short --ignored | /usr/bin/grep '~'` in the clone: nothing.
`/home/analog/gopwx`: gone. `wc -m CLAUDE.md`: 39991, not touched.

## Not run, not measured

- `test_wave_markers` (issue 1488; it names no proc I changed).
- Nothing was looked at as pixels: the wrapped message in the Axes dialog, the picture
  after a box that was taken back, a tab coming back fitted.
- What `wviewer::axis_grabbed` replaced by "always" costs the user beyond row FU29:
  `c_p1.tcl` drove a left drag and a left click inside the plot both ways and found no
  window, step or line that differs.
- A tab with a digital strip (the stored view never held its band), a tab under Shared
  X, a tab whose strip lost or gained a trace while it was hidden (the record's rule is
  the one for a strip with the traces it was drawn with).
- Two viewer windows; real X events (every gesture is `event generate`).
- The sentence `wviewer::zoom_to` says when the write bracket refuses: by reading only.

## Decisions that are the user's

1. The words of the messages. In full, with `<...>` for what varies:
   - Graph > Axes..., under the fields: `<X min|X max|Y min|Y max>: '<typed>' is not a
     finite number. Type a plain decimal number such as 0.25, -3 or 1e-6, or leave the
     field blank for an automatic axis.`
   - `wviewer::apply_range: <x1|x2|y1|y2> '<typed>' is not a finite number; type a plain
     decimal number such as 0.25, -3 or 1e-6 (or {} to leave that end as it is). Nothing
     was changed.`
   - After a box too deep to show: `wviewer: this zoom is deeper than an axis can show:
     the two ends of its window would read the same number. The view is left as it was;
     zoom out with u or View > Fit before zooming in elsewhere.`
   - `wviewer::zoom_to: no waveform viewer window is open for '<token>' (it was closed,
     or the token is misspelled); open that session's viewer and give the command again.
     Nothing was changed.`
   - `wviewer::zoom_to: the strips of this viewer cannot be read just now (it is being
     redrawn, or another window holds the engine); give the command again. Nothing was
     changed.`
   - `wviewer::zoom_to: the viewer's window could not be written just now (another
     window holds the engine); give the command again.`
   - `wviewer::zoom_to: <why>. Nothing was changed.` where `<why>` is one of:
     `the windows are not a list of strips with their windows; the windows are written
     {<strip> {x1 <number> x2 <number>} ...}, for example {0 {x1 0 x2 1}}`;
     `strip '<n>' is not in this viewer (it has strips 0 to <last>; the strip may have
     been deleted since the line was written); name a strip that is on screen` (with one
     strip: `it has strip 0 alone`);
     `strip <n> is named twice; give each strip once, with all its axes in one entry`;
     `strip <n> has no window; the windows are written {<strip> {x1 <number> x2
     <number>} ...}, for example {0 {x1 0 x2 1}}`;
     `strip <n>: '<word>' is not an end of an axis; the ends are x1 x2, y1 y2 and, on a
     digital strip, ypos1 ypos2`;
     `strip <n>: <end> '<typed>' is not a finite number; type a plain decimal number
     such as 0.25, -3 or 1e-6`;
     `strip <n>: <end> is given without <other end>; an axis is named by both its ends,
     for example {x1 0 x2 1}`;
     `strip <n>: <end> and <other end> are the same number (<value>), a window of no
     width; give two ends that differ`.
2. A box too deep to show is taken back and said. The other choice was a line the
   replay takes (a window of no width on screen, an empty plot).
3. A whole number with a leading zero (`010`) is refused in the three doors, because
   Tcl reads it as 8 and the engine as 10. The other choice: take it as the engine does.
4. What a tab that was not on screen keeps: a window the engine moved there (a box, a
   drag, a pan) stays when a run arrives, as it stays in the tab on screen; only axes
   nobody moved are fitted. Built on the driver's word for item 7.
5. Windows shown already: `wviewer::zoom_to` answers 0 and says nothing.
6. The eyes: the Axes dialog with a refused field (the sentence wraps inside the
   dialog at 340 pixels; not looked at).

## New defects (none made by this change)

1. **Graph > Axes... takes two equal ends and two ends the larger first** (`c_p2.tcl`,
   `logs/c_c_p2.gopw.a.log`): X min `0.5`, X max `0.5`, OK: the dialog closes, the strip
   reads `0.5 0.5` (an empty plot) and the model holds it; X min `1`, X max `0`: the
   strip reads `1 0`. Neither stalls; both as before this stage.
   `wviewer::apply_range` takes them as well. Not in my list, so not cured: the typed
   command refuses the first and orders the second since this pass, the dialog does
   neither.
2. **The engine's redraw still stalls on a window with an infinite end** (Open 3 of the
   issue file). The viewer's three doors are closed; `xschem setprop ... x2 inf` typed
   by hand, and a graph embedded in a schematic whose file holds such a range, are not.
3. **A typed `wviewer::zoom_to` moves the strips it names and no others**, where the
   engine's gesture moves the X of every strip of the subwindow (the second half of the
   verifier's note 5; not decided, listed under Limits in the issue file).

## Faults of my own, cured

The first cut of `c_run.sh` handed the binary a bare script name after a `cd` into the
clone: `couldn't read file`, rc 0, zero probe lines; the wrapper now makes the path
absolute (TEST_LESSONS.md). The first cut of the message after a deep box and of the
comment above it quoted the number of figures a rect keeps, which no row checks; both
now name `dtoa()` or no number. No run of mine was ended by a `timeout`, so no
emergency-save folder in `/tmp` is mine.

## Time

Started 00:42, receipt closed 01:17 (machine time). Item 7 inside its box of 30 minutes.
