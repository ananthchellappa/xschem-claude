# Crew C, fix — one-axis zoom with the pointer in the graph (issue 1910)

Agent: fix. Clock: 2026-12-04, 23:07 to about 23:35. Clone `/home/analog/gopa`, on the
driver's checkpoints of stages A and B. Probes and logs: `/home/analog/gbs/C/`. Throwaway
copy with two guards taken out: `/home/analog/gopax` (left in place for the driver).

## What changed

`src/wave_viewer.tcl`, Tcl only; no C, no rebuild.

- `wviewer::strip_bindings`: nine new binds on the viewer's canvas.
  `<Control-Shift-Button-4>`, `<Control-Shift-Button-5>` and `<Control-Shift-MouseWheel>`
  call `wviewer::wheel_bind` with the new `mods` word `ctrlshift`;
  `<Alt-Shift-Button-4>`, `<Alt-Shift-Button-5>` and `<Alt-Shift-MouseWheel>` with
  `altshift`; `<Control-Alt-Shift-Button-4>`, `<Control-Alt-Shift-Button-5>` and
  `<Control-Alt-Shift-MouseWheel>` are `{break}`. Every one ends in `break`.
- `wviewer::wheel`: the two words. Both call `wviewer::wheel_zoom` with its `axis`
  argument (`x` for `ctrlshift`, `y` for `altshift`), the arms issue 0191 built for
  Ctrl-wheel over the numbers of an axis. The strip is the one under the event's own
  pixel (`wviewer::strip_at_pixel`), and the pointer mirror's (`wviewer::graph_at_pointer`)
  only when the pixel is in no strip. The arms for `0`, `shift` and `ctrl` are the lines
  they were.
- `wviewer::wheel_zoom`, `wviewer::wheel_bind`, `wviewer::axis_wheel_window`: not touched.

Other files: `tests/headless/test_wave_wheel_axis_1910.tcl` (new),
`tests/run_regression.tcl` (the suite in `hcases` and in `dcases`, with a paragraph each),
`tests/headless/test_wave_viewer.tcl` (row G1s lists every sequence the canvas may carry:
the nine new ones added, in Tk's own spelling of them),
`doc/claude/specs/waveform_viewer.md` (the wheel list of item 19: the two chords, a table
of all wheel gestures, how the strip is chosen, the limits),
`src/startup_quiz_bank.tcl` (question `wv-wheel-one-axis`, kind `shipped`, topic
`Waveform viewer zoom`, a new topic because `Waveform viewer` already holds six; the
explanation is 315 characters), `doc/claude/issues/1910-waveform-viewer-one-axis-zoom-with-the-pointer-in-the-graph.md`.

The viewer has no menu hint and no Help text that lists wheel gestures (a search of the
non-comment lines of `src/wave_viewer.tcl` for "wheel" finds the binds only), so the list
of gestures that was updated is the spec's.

## The engine was asked first

`xschem get graph_axis_wheel_map 1 x 348 in`, for a pixel inside the plot box
(`xschem get graph_plotbox_at` 1) of a strip on the window 0 to 1, answered
`0.049962836988222015 0.84996283698822206`: a window 0.8 wide, and the data X under the
pixel (`xschem graph_coord`) was 0.2498141849411101 before and after the write. So the
engine answers inside the plot area and anchors at the pixel (it clamps the pixel to the
plot box, and a pixel inside is taken as it is). Nothing needed curing for X.

For Y it answers and anchors too, for the plot box it is asked in. See "New defects" 1 for
what happens when the box changes its height.

## What the chords did before

On the base build `/home/analog/gb07`, wheel events on the viewer's canvas in the plot area
of a strip: Ctrl-Shift-wheel ran the Ctrl-wheel zoom of both axes (row WA4 there: Y of the
pointed strip changed too); Alt-Shift-wheel ran the Shift-wheel pan (row WA7 there: X of
every strip moved from 0..1 to 0.05..1.05, Y untouched).

## Red first

The suite file of the clone run with the base build
(`cd /home/analog/gb07 && env -u DISPLAY AUDIT_DISPLAY=private timeout 400
tests/headless/gated_xschem.sh [--nogui] --pipe -q --nolog --script
/home/analog/gopa/tests/headless/test_wave_wheel_axis_1910.tcl`; logs
`/home/analog/gbs/C/final/base_nogui.log` and `base_disp.log`):

- without a display: 10 red, 8 green. Red: WAP1 (two rows), WAP2 (two), WAP3 (two), WAP6
  (two), WAP7, WAP8. Green there, as they should be: WAA0, the controls WAP4 (three rows),
  WAP5 (two), WAP9, WAP10.
- on a private display: 39 red, 49 green. Red beyond the ten above: WA3 (one row: Y
  kept), WA4 (two: the window of Ctrl-wheel over the X numbers, and Y byte for byte), WA5
  (two), WA6 (two), WA7 (three), WA8 (two), WA9 (two), WA10 (two), WA11 (one: Alt-Shift in
  the Y margin), WA12, WA14 (one), WA15 (two), WA16 (one: anchored in its own window), WA17
  (two), WA18 (two), WA19 (one), WA20 (two). Green there: the fixture rows, the engine's
  answers, the teeth rows, the X rows of WA4 that the Ctrl-wheel zoom of both axes also
  satisfies (width, anchor), WA13 (the three older gestures in both spellings, ten rows),
  WA21.

Guards taken out in the throwaway copy `/home/analog/gopax` (both at once, their rows do
not overlap; log `/home/analog/gbs/C/break_disp2.log`, 10 red, 78 green):

- the three lines of `wviewer::wheel` that take the strip from the event's pixel: WAP1 (two
  rows), WAP2 (two), WA10 (Alt-Shift with the pointer mirror on strip 0: strip 0 zoomed and
  strip 1 did not), WA18 (Ctrl-Shift in subwindow 2 with the mirror on subwindow 1). Row
  "WA10 Ctrl-Shift-wheel with the pointer mirror on strip 0" stays green without the guard:
  with one subwindow X goes to every strip whichever strip is named. It is a statement
  about the result, not a guard; WA18 holds the guard for X.
- the three `{break}` binds of Ctrl-Alt-Shift: WAP8, WA12 (the chord ran the Alt-Shift arm:
  Tk gave it to the bind registered last), WA20 (two rows).

## The suite

`tests/headless/test_wave_wheel_axis_1910.tcl`: 18 checks without a display, 88 on a
display, `OVERALL: ok (N checks)` then `RESULT:` last, the watchdog of `scratch.tcl`
armed. Without a display it prints one `skip:` line for the rows that send wheel events
(WA0 to WA21). On a display it prints a `skip:` line for the Alt rows only if Tk does not
read modifier Mod1 as Alt there (it does on the private Xvfb: no skip). Run three times on
the display arm after the last change: 88, 88, 88.

The tolerance of the "same value under the pointer" rows is one thousandth of a pixel in
data units (window span / plot box pixels / 1000). A window goes from the engine to the
strip as decimal text, so byte equality is not owed; a wrong anchor is off by a share of
the window. Rows that compare two gestures (the chord in the plot area against Ctrl-wheel
over the numbers of the axis at the same pixel along it, the two spellings of the wheel)
compare the strips' tokens as text.

The Y windows of the fixture start at 0.1, not 0, on purpose, and rows WA7 and WA19 assert
that the plot box stood still over the gesture: see "New defects" 1.

"A digital strip" of the plan: no strip of the viewer is one. `wviewer::graph_props`
writes no `digital` token; traces of a digital database are drawn in ordinary strips. Row
WAP10 holds that premise, because the Y arm of `wviewer::wheel_zoom` writes `y1`/`y2` and
the engine answers a digital strip's window in `ypos1`/`ypos2`. "A strip with a frozen
range" is read as: a strip whose window is in the model (every row after `stage`), against
one nobody zoomed yet (row WA3, model windows empty).

## Suites run

All through `env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh [--nogui]`,
in the clone, one at a time; summaries in `/home/analog/gbs/C/others/SUMMARY` and
`/home/analog/gbs/C/final/SUMMARY`. The load average was 5 to 10.

| suite | arm | verdict |
|---|---|---|
| test_wave_wheel_axis_1910 | no display | PASS, 18 checks, 1 skip line |
| test_wave_wheel_axis_1910 | display | PASS, 88 checks (three runs) |
| test_wave_grid | no display | PASS, 508 (run first; again after the last edit) |
| test_wave_grid | display | PASS, 762 |
| test_wave_viewer | display | PASS, 536 (red on row G1s before its list was extended is the expected effect; not run in that state) |
| test_wave_viewer | no display | PASS, 59 |
| test_wave_subwindows | display | PASS, 609 |
| test_wave_subwindows | no display | PASS, 302 |
| test_wave_axis_zoom | no display | PASS, 200 |
| test_wave_axis_zoom | display | **FAIL, 1 red of 370: CV2c. The same row is red on the base build with the same figures** (see "New defects" 1 and 2) |
| test_wave_trace_menu | display | PASS, 407 |
| test_wave_sigbrowser | no display | PASS, 154 |
| test_wave_sigbrowser_keys | display | **FAIL, 3 red of 49: BK22, BK29, BK31. The same three are red on the base build** (see "New defects" 3) |
| test_wave_empty_strips | display | PASS, 98 |
| test_wave_clear_all | display | PASS, 76 |
| test_wave_hilight | display | PASS, 196 |
| test_startup_quiz | no display | PASS, 319 |
| test_startup_quiz | display | PASS, 404 |
| test_issue_stamp | no display | PASS, 102 |
| test_suite_watchdog_1403 | no display | PASS, 40 (row W20h reads every registered suite for its deadman) |
| test_home_isolation | no display | PASS, 123 (row G2 reads every script that starts xschem) |

`tclsh tests/headless/issue_stamp.tcl` answers `ISSUE-STAMP: ok (0 problems)`.

Not run: `test_wave_markers` (it names `strip_bindings`; CLAUDE.md records that it times
out under `run_suites.sh` on either display, issue 1488). The full regression, by rule.

## Report only (not built)

Measured with `/home/analog/gbs/C/probe_embedded.tcl` (log `probe_embedded.log`): the wheel
sent to the engine with `xschem callback .drw` on a private display, a graph embedded in an
empty schematic, `graph_use_ctrl_key` 0, first with the default wheel table and then with
the eight `xschem bind wheel` rows of `src/cadence_style_rc` evaluated.

1. **A graph embedded in a schematic.** Ctrl-Shift-wheel in the plot area is the
   Shift-wheel zoom: X alone, anchored at the pointer, the window 0..1 became
   0.0501..0.8501 on wheel up and -0.0501..1.1499 on wheel down (0.8 in, 1.2 out, so one in
   and one out do not give the window back); Y and the canvas untouched. The same with both
   tables. Alt-Shift-wheel: the graph and the canvas are untouched. Alt takes the event
   away from the graph (`waves_selected`, src/callback.c) and it is looked up in the canvas
   wheel table (`handle_mouse_wheel`).
2. **The schematic canvas under `src/cadence_style_rc`.** Ctrl-Shift-wheel has no row: the
   origin and the zoom did not move. Alt-Shift-wheel is `edit.transpose_up_selection` /
   `edit.transpose_down_selection`: the bus index of the selected pins and labels moves by
   one (spec `doc/claude/specs/bus_transpose_scroll.md`). With nothing selected nothing
   moved. The probe evaluated the rc's wheel rows only, so the action's Tcl helper
   (`bustranspose_apply`, `utils/bus_transpose.tcl`) was not loaded and the action printed
   "invalid command name": that is the probe's, not the product's. Not measured: the chord
   with a pin selected, and the whole rc loaded.
3. **Alt on an X server running on Windows.** Not measured (the user's screen was not
   touched, not even to read its modifier map). What the bind assumes: Tk's `Alt` is
   whichever of the modifiers Mod1 to Mod5 carries the keys `Alt_L`/`Alt_R` in the server's
   modifier map; when no modifier carries them an `<Alt-...>` bind never fires. The engine
   reads Alt as Mod1 directly (`SET_MODMASK`, src/callback.c), and the viewer already binds
   `<Alt-ButtonPress-1>` and `<Alt-Shift-Key-P>` on the same assumption, so the new bind
   needs nothing the tree did not need before. The suite drives the chord as Mod1 (state 8)
   and first checks, on a scratch window, that Tk reads that as Alt. On the common Windows
   X servers the left Alt key is on Mod1; the right Alt key of a layout that has AltGr is
   usually another modifier and would not count. The read-only check on the user's screen
   is `xmodmap -pm` in a terminal there (look for `Alt_L` on the `mod1` line).
   Windows itself: left Alt+Shift is the default hot key that switches the input language,
   and Ctrl+Shift the one that switches the keyboard layout, when more than one is
   installed; both act when the modifiers are released with no other key pressed, and a
   wheel turn is not a key. So on a machine with two input languages each of the two chords
   can switch the language or layout as it is released. It is turned off in Windows
   (Settings, Time and language, Typing, Advanced keyboard settings, Input language hot
   keys). Not measured here.

## Decisions that are the user's

1. **Ctrl-Alt-Shift-wheel does nothing.** I picked this to go on: the chord contains both
   new chords, and without a bind of its own Tk gives it to whichever was bound last (seen
   in the copy with the bind out: it ran the Y zoom). The other choices: X, Y, or the
   Ctrl-wheel zoom of both.
2. **The strip of the two new chords is the one under the event, not the pointer
   mirror's.** Ctrl-wheel keeps the mirror (untouched, as asked). Giving Ctrl-wheel, the
   plain wheel and Shift-wheel the same rule would be a change to gestures this stage was
   told to leave alone.
3. **Whether a graph embedded in a schematic and the schematic canvas get the two
   chords.** On an embedded graph Ctrl-Shift-wheel already zooms X alone in the plot area
   (with the 0.8 / 1.2 step); Alt-Shift-wheel there is taken by the canvas, where the
   Cadence profile uses it for the bus index. Giving the embedded graph Alt-Shift-wheel
   means taking it from that edit while the pointer is over a graph.
4. **Alt-Shift on Windows** (report 3): keep the chord as asked, or offer a second
   spelling. Nothing was built for it.

## New defects (none made by this change; each with a reproduction)

1. **A Y zoom moves the value under the pointer when the step changes the height of the
   plot box.** The engine reserves a second row under the plot box on demand
   (`setup_graph_data`, `graph_sweep0_fits`, src/draw.c); a Y number near the box's bottom
   edge is one of the demands. Reproduction on the display arm
   (`/home/analog/gbs/C/probe1.tcl`, log `probe1.log`): the viewer with two strips, the
   lower one on the window 0..2.5, the pointer a quarter up its plot box (pixel 348,598),
   one Alt-Shift-wheel up. The box was 398..664 before and 398..687 after, the window
   became 0.1244..2.1244 (the engine's answer for the box before), and the value under the
   pointer went from 0.6221 to 0.7428: about 6 percent of the window, 17 pixels. The next
   two steps in, with the box standing still, kept 0.7428 to 15 digits. Three steps out:
   the third brought the row back and the value went to 0.5920. Ctrl-wheel in the plot
   area does the same (same log, "ctrl-body": 0.6221 to 0.7428), and Ctrl-wheel over the Y
   numbers too (defect 2). An X zoom is not affected: the row changes the box's height,
   not its width.
   A cure in the viewer was built and taken out: after the zoom, slide the window so the
   value is back under the pixel (once). In the case above the slid window put the lowest
   number back on the edge and the row came back: measured, the box's bottom edge was at
   664 again after the gesture. By arithmetic (not measured) the slid window is about
   0.006..2.006 and the value is then as far off on the other side. No window of that width
   keeps the value at that pixel in this case, so the cure is in the rule that reserves the
   row (for example: decide the row without the Y numbers, or keep it while a zoom gesture
   lasts). That is an engine change with its own rulings; not attempted in this stage.
2. **Row CV2c of `tests/headless/test_wave_axis_zoom.tcl` is red on the base build, and
   the suite is in no list of `tests/run_regression.tcl`.** `cd /home/analog/gb07 && env -u
   DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh test_wave_axis_zoom`: 1 red
   of 370, "CV2c THE FIXED POINT on Y in the viewer ... before=0.6268205020373714
   after=0.7471413288450115" (log `/home/analog/gbs/C/base_axis_zoom_disp.log`). It is
   defect 1 seen through Ctrl-wheel over the Y numbers. The same row is red in the clone;
   this change does not touch that arm.
3. **Rows BK22, BK29 and BK31 of `tests/headless/test_wave_sigbrowser_keys.tcl` are red on
   the base build; the suite is in no list either.** Same command with that suite name in
   `/home/analog/gb07`: 3 red of 49 (log `/home/analog/gbs/C/base_sigbrowser_keys_disp.log`).
   The rows are about the binding registry (a Tcl-backed row, the ctrl+alt row of the live
   table, unbind). Not looked into further; unrelated to the wheel.

## Left, not measured, not done

- The chord while a drag is held, over the Signal Browser and the tab bar, with two viewers
  open: the verifier's interleavings; no row here. The viewer with no results has one row
  (WA1: nothing raised, one strip).
- The chords with the whole `src/cadence_style_rc` loaded, and with a pin selected.
- Anything on the user's screen: Alt there, the Windows hot keys, and how the zoom looks.
  A look by the user is owed for the two chords on the real screen (the driver files it).
- `test_wave_markers` (see above).
- Six ignored autosave files are in the clone (`git status --short --ignored |
  /usr/bin/grep '~'`); the newest is from 22:00:58, before this agent started at 23:07.
  None is from this stage; they were left alone.
