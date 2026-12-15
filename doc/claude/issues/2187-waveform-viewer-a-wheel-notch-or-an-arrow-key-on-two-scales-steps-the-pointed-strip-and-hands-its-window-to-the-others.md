# 2187 — Waveform Viewer: a wheel notch or an arrow key where a logarithmic strip stands beside linear ones steps the pointed strip and hands its X window to the others

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=4`

Item K of the twelfth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-10 with its recommendation
(`in-the-waveforms-window-the-wheel-and-the-arrow-keys-step-each-strip-by-itself`, option `build`:
"Step the pointed strip and hand its window to the others. Where the window holds two scales;
strips of one scale, and Shared X on, as now; the undo step of a Ctrl-wheel notch kept."; first
written down as Open 3 of issue 2141). Receipt:
`doc/claude/left_1915_batch/receipts/R12-K-fix.md`; probes and logs in `/home/analog/gbs15/R12/K/`.

## What a user did and saw

A transient of 10 ns in the Waveforms window on three strips, the third set to `Log X` on its axis
menu, Graph > `Shared X Axis` off. A zoom box dragged with the right button: every strip on one
span (issue 2141). Then, with the pointer in a strip, the wheel with Shift held (or the keys Left
and Right), the wheel with Ctrl held, the wheel with Ctrl and Shift held, or the zoom keys `Z` and
Ctrl-z: the logarithmic strip and the linear ones parted a little more at each notch, and the
time under one strip was no longer the time under the next.

Measured on the code before this change with suite `test_wave_wheel_two_scales_2187` (the measure
is the difference of the worst end over the sum of the two, as in issue 2141's table; the ends
themselves differ by about twice that):

| gesture | the ends differ by |
|---|---|
| Shift-wheel, one notch, the pointer on a linear strip | 0.71 % |
| Shift-wheel, one notch, the pointer on the logarithmic strip | 0.83 % |
| Shift-wheel, one notch back on the logarithmic strip, then ten on a linear strip | 5.5 % |
| Ctrl-wheel, one notch in, on a linear strip | 3.1 % |
| Ctrl-wheel, one notch out, on the logarithmic strip | 2.2 % |
| Ctrl-wheel, ten notches in | 15.5 % |
| Ctrl-wheel, ten in on a linear strip, then ten out on the logarithmic strip | 10.3 % |
| Shared X on, an AC result whose FIRST strip is put on `Linear X`: Shift-wheel, one notch | 53.8 % |
| the same state, Ctrl-wheel, one notch in | 52.5 % |

The next box, pan or drag put the strips together again.

**Why.** The wheel and the arrow keys of the Waveforms window are the viewer's own
(`wviewer::wheel`, which calls `wviewer::pan_x` and, through `wviewer::zoom_step`,
`wviewer::wheel_zoom`). Each strip's new window was worked out from that strip's own: a twentieth
of its span, a zoom about the pointer's place in it. A window is stored as its values on a linear
X and as their powers of ten on a logarithmic one, so a twentieth of the logarithmic strip's
window is another piece of time than a twentieth of the linear strip's beside it.

## What it does now

**Where a sub-window holds a logarithmic and a linear strip, a wheel notch or an arrow key steps
the strip under the pointer, and every strip of the sub-window that was WITH it is handed that
strip's new window in its own scale**: the values on a linear X, their powers of ten on `Log X`.
A strip is with the pointed strip when, before the step, it showed the pointed strip's span: to
a millionth of the window between two strips of one scale; between a `Log X` strip and a
linear one to the LARGER of that and what the eight figures the engine writes a window with
can differ by (2e-7 of the number, in the unit the strip stores: a `Log X` strip's powers).
So the state after a plot, after a box or a pan that LEFT the strips on one span, and after an
earlier notch counts, at every width a designer can draw (rows `K2187-16`), and two strips of
one scale typed a part of a window apart stay apart (rows `K2187-22`). Every other
strip steps by itself, as before this issue (the ruling R1 on the second reading,
`/home/analog/gbs15/R12/rulings12_K1.md`). The pointed strip moves exactly as it did before (a
twentieth of its window at Shift-wheel and at the keys Left and Right; the zoom about the
pointer at Ctrl-wheel, Ctrl-Shift-wheel, `Z` and Ctrl-z). After one notch and after ten, in and
out, the strips that were on one span are on one span.

- **A Ctrl-wheel notch is still one undo step for the whole window**: one `u` puts every strip
  back, `U` gives the notch again, and notches made quickly after each other are one step (issue
  1917). A Shift-wheel notch and an arrow key are no undo step, as before.
- **The Y windows are as before**: Ctrl-wheel zooms the Y of the pointed strip alone; a step on X
  moves no strip's Y.
- **Strips of one scale step as before**: each by its own window.
- **Graph > `Shared X Axis` on with the plain strips first is as before**: the first strip's own
  step is every strip's, wherever the pointer is (the viewer already hands the first strip's
  window to the others in their own scale there, and the notches agreed).
- **Shared X on and the FIRST strip of the user's own kind** (an AC or a noise result whose first
  strip was put on `Linear X` by its axis menu; such a first strip hands its window to no plain
  strip, issue 2082): the strip under the pointer steps and hands its window over, as with Shared
  X off.
- **A strip that showed ANOTHER span before the notch is not handed the pointed strip's.** A
  window typed in Graph > `Axes...` for one strip (Shared X off) is carried along by that
  strip's own step, as before this issue, on a strip of either scale; after a Ctrl-wheel notch
  one `u` gives the typed window back (Open 4; rows `K2187-10`, `K2187-12`).
- **A strip of ANOTHER RESULT** (a noise or an AC result read beside the transient and plotted on
  a strip of its own: issue 2073) is never with a strip of the result in view, whatever its
  window: a notch on a time strip leaves it on its own sweep, moved by its own step as before
  this issue, and a notch on it hands the time strips nothing (rows `K2187-11`).
- **The pointer over a strip that shows nothing** (Graph > `Add Graph`, no trace yet, its X the
  default `0 .. 10 us`): the strips with curves step by themselves as before this issue and stay
  on the run (rows `K2187-13`). (Since issue 2273 the step is made through the first strip
  that holds a waveform, and the empty strip is put on its span.)
- **From the full view of a transient** (the linear strips from time zero, the `Log X` strip
  from the run's lowest positive time) the strips count as with each other. A window of a
  linear strip that begins at zero, below it, or at the dust a round trip leaves above it
  (`1e-25`) is handed to the `Log X` strip as that lowest time to the window's upper end, so a
  step in and a step out, a key right and a key left, bring the `Log X` strip back onto its
  start (the ruling R2; rows `K2187-14`, `K2187-8`). EVERY OTHER lower end is handed as it is,
  also one below the result's lowest X: 500 Hz has its place under a sweep that starts at
  1 kHz (the last rulings' L2; rows `K2187-17`).
- **One `u` after a Ctrl-wheel notch that handed its window brings back every strip's window of
  before the notch**, the handed ones too (row `K2187-20`). A Shift-wheel notch and an arrow
  key are no undo step, for the pointed strip and the handed ones alike (issue 1917).
- A second sub-window, and the strips of another tab, are not moved by a notch in the first.
- The session log's line of a zoom notch (`wviewer::zoom_step`) is as before; given again
  (Tools > `Replay action log...`) on the same strips it ends on the windows the session ended
  on.

Code: `wviewer::x_step_hands` (where the rule holds), `wviewer::x_handed` (a window as another
strip stores the same span, by `wviewer::x_unit`, the conversion Shared X makes; a logarithmic
strip's lowest point), `wviewer::x_withs` and `wviewer::x_with` (which strips are with the
pointed one; `wviewer::x_one_window`, `wviewer::x_with_tol`, `wviewer::x_with_figs` and
`wviewer::x_end_tol` for "one span"; `wviewer::x_no_log_place` for an end with no place;
`wviewer::db_xlow` for the lowest positive X from the front; `wviewer::strip_results`
for "another result") and `wviewer::x_low` (the lowest positive X of a result) in
`src/wave_viewer.tcl`, asked by `wviewer::wheel_zoom` and `wviewer::pan_x`. The right-button box,
the middle-button pan and the drags are the engine's and hand their window over since issue 2141;
nothing of theirs is changed.

Issue 2141's Open 3 is answered here.

## Limits

- **A strip on Log X has no place for a time of zero or less, so it begins at the run's lowest
  positive time there.** A window of a linear strip whose lower end is zero, below zero, or
  closer to zero than a billionth of the window's width (the dust a step out and back leaves)
  is handed to the logarithmic strip as `lowest positive time .. the window's upper end` (the
  place the engine begins a logarithmic full view at); nothing is said. A window with such a
  lower end that ENDS at or below the lowest time has no place at all: the logarithmic strip
  is left on its window and from there is NOT with the pointed strip; it steps by itself.
  **(Cured by issue 2274: the strip is marked where it loses its place and goes with the
  others again when their window is back on the data. What follows is how it stood until
  then.) So a `Log X` strip that WAS with the pointed one is left behind when the whole window goes
  left of the data, and does not rejoin by itself** (thirty keys Left past the first time step
  and thirty Right: the linear strips are back on their window, the `Log X` strip is not; row
  `K2187-18`); `f` shows all. Nothing remembers which strip was with the pointed one, and by
  the windows alone it cannot be told from a `Log X` strip the designer typed apart, which
  keeps its own window through the same pan (rows `K2187-21`). Open 7. **The other way
  likewise**: forty notches out on the `Log X` strip pass the powers a number holds, the linear
  strips stay behind, and the strips are apart until a box, a pan or Fit (`f`). The lowest positive time is the loaded data's: found from the front
  where a data set's X ascends (every transient, AC and noise result; a few steps of halving),
  walked only for a data set that does not ascend (`wviewer::db_xlow`, row `K2187-19`), and
  kept per file (its name, analysis, time and size on disk; for the result in view also its
  number of points and its first two X values as the engine holds them: row `K2187-15`).
- **The lowest time is read from the front where a data set's first value is below its
  last.** A data set whose X goes up AND down between them (time restarting inside one plot,
  a nested sweep) is read as if it ascended, so a `Log X` strip can start right of its lowest
  data there; `f` shows all.
- **Far out in time, where a window is narrower than about a millionth of the time itself**
  (windows of 10 ns at 9 ms), a `Log X` strip and a linear strip a good part of a window apart
  count as on one span, and a step puts one on the other's window: the engine's own eight
  figures cannot tell them apart. Two strips of ONE scale are told apart to a millionth of the
  window there too (rows `K2187-22`).
- **(Cured by issue 2274: the engine's pan starts the `Log X` strip at its lowest point.
  How it stood:) A middle-button drag that takes the linear strips below zero leaves the `Log X` strip
  where it was** (the engine writes no window that begins below zero on a log scale; older,
  the same before the round): the strips are then not on one span and the next notch steps
  each by itself. Open 5 and Open 7.
- **The kept lowest time is the loaded data's until the viewer reads the file again**: after a
  run rewrote the file and before the viewer has read it, a round trip starts the `Log X`
  strip at the OLD run's lowest time (the curves in view are the old run's). One kept entry
  per file and analysis, never dropped.
- **A window typed with a lower end at or below zero** (`-5n .. 10n` at the full view) is
  handed the `Log X` strip's window when the POINTER IS ON THAT STRIP: by the windows alone it
  cannot be told from a strip that was zoomed out past zero with the others. `f`, or Graph >
  `Axes...`, gives it back. With the pointer on a linear strip it is carried by its own step.
- **With the pointer on the `Log X` strip the linear strips are handed ITS window**, which
  begins at the lowest positive time, not at zero: after a key right and a key left there the
  linear strips begin at that time (0.25 ns of 10 ns in the suite's run, 1 ps of 100 ns on the
  bench `test_ac`), and the `Log X` strip is on its start. Fit (`f`) puts every strip on its own
  start and gives zero back; a round trip on a linear strip afterwards does not.
- **(Cured by issue 2274. How it stood:) The engine's right-button box and middle-button pan still hand a time window to a strip of
  another result** (issue 2141, older; measured on both trees by the second reader's `p13.tcl`):
  Open 5. Fit does not give such a strip its own sweep back (older, both trees).
- A strip that holds traces of two results is with no strip of one result: it steps by itself.
- **Where the pointer is in no strip** (a key pressed with the pointer beside the strips, View >
  `Zoom In` and `Zoom Out`) the step is made by the strip the viewer takes for it as before: the
  strip the pointer was last over, the first strip when it was over none. Its window is handed to
  the others from there.
- **A line `wviewer::zoom_step` of a session log written before this issue** names the gesture,
  not the windows: given again now it steps as the wheel does now, so on strips of two scales a
  replay ends on one span where that session ended a few per cent apart.
- **Shared X on with the plain strips first, the pointer on the logarithmic strip, a Ctrl-wheel
  notch**: the zoom is the first strip's, and it is made about that strip's left edge, not about
  the time under the pointer (seen with a probe, the same before this issue; the builder's finding F1 in
  the receipt). Not changed here: the card says "Shared X on, as now". Open 2's other way would cure
  it.
- A Shift-wheel notch and an arrow key write no line in the session log (issue 2141, Open 5; not
  this issue's), so a session with pans is not given again onto its own windows: Open 6.
- Two graphs embedded in a schematic's sheet are the engine's (issue 2141, Open 2); the viewer's
  wheel is not theirs.
- The ends handed to a strip of the other scale are kept to the figures a rect holds (issue
  2141's Limits): two strips can differ in the last figure shown by Graph > `Axes...`.
- **After Graph > `Keep Selected Only` (Alt-Shift-D, issue 2161; the join of the two, 11
  December)** the rule holds on the strips the key leaves as on strips built that way, and
  nothing had to be changed for it. The hand-over asks the strips of the moment (their
  scales, their windows, the strip under the pointer as the strips lie after the key), and
  what is kept between two notches, the lowest positive X of a result (`wviewer::x_low`), is
  kept by the file's name and its analysis, never by a strip's number: a Log X strip that
  moved up to the number a linear strip had is answered its own result's lowest time. The
  key moves no window, so a Log X strip that was left behind before it (the Limit above) is
  behind after it too. Bands `K2187-J1` to `K2187-J7` and `K2187-JL` of the suite.

## Open

1. **CONFIRM: with Shared X on and the first strip of your own kind, the strip under the pointer
   steps and hands its window over** (the state the card measured at up to 54 %). The card's words
   are "Shared X on, as now"; as now there the strips part, so the rule is built for that state
   too, and Shared X on with the plain strips first is left exactly as it was. The other way:
   nothing changed with Shared X on at all (the strips of that state go on parting until the next
   box, pan or drag).
2. **CONFIRM: with Shared X on and the plain strips first, the step stays the FIRST strip's own,
   also with the pointer on the logarithmic strip** (as before: a twentieth of the first strip's
   window, not of the pointed strip's decades). The other way: the pointed strip's step there
   too, which would change what a notch does in a state where the strips agreed.
3. **CONFIRM: the zoom keys `Z` and Ctrl-z and View > `Zoom In` / `Zoom Out` follow the same
   rule** (they are the Ctrl-wheel's step by another door, one function). The other way: the
   wheel and the arrow keys alone.
4. **CONFIRM (rewritten by the ruling R1): the window is handed only to the strips that were
   WITH the pointed strip before the notch** (on its span to a millionth of the window, and
   between a `Log X` strip and a linear one to the larger of that and what the engine's eight
   written figures can differ by; the start of a plot and the state after a box or a pan that
   LEFT the strips on one span count). A strip on a window of its own (typed in `Axes...`, another
   result's, an empty strip's default) steps by itself, as before this issue. The other way, as
   first built: every strip of the sub-window is put on the pointed strip's span. It wrote a
   time window onto a strip of frequency, replaced a typed window with no `u` after a pan, and
   threw the curves out of view from an empty strip (the second reading's F1, F4, F5).
5. **BUILT BY ISSUE 2274 (was: open, not built, recommendation `build`): the engine's box and pan hand a
   time window to a strip of another result.** Measured by the second reader on both trees
   (`/home/analog/gbs15/R12/Kv/p13.tcl`, `box-on-time`): a right-button box on a time strip
   writes the box's times onto the noise strip beside it. The hand-over of a box and a pan is
   made in C inside the gesture (`graph_shares_x()` names the group by the rect's `sim_type`
   token and its selection; the viewer's strips carry no such token), and no Tcl is asked
   between the gesture and the write. The one Tcl road, a `sim_type` token on the strip's rect,
   is also what the engine reads when it draws the strip: not shown to leave the drawing as it
   is, so not taken. Options: (a) as it is; (b) the engine's group test asks what
   `wviewer::x_with` asks of a strip's traces (a change in `src/draw.c`). Recommended: (b).
   The same ground, measured by the second closing reader
   (`/home/analog/gbs15/R12/Kv/c2/r1.tcl`, part `PANFIRST`): a middle-button drag of 60 px to
   the right as the FIRST gesture on a 100 ns run takes the linear strips to `-6.22 .. 93.78 ns`
   and leaves the `Log X` strip on `0.1 .. 100 ns`; after one Ctrl-wheel notch the strips are
   392 px apart, 499 px after three; the same windows to every figure before the round.
6. **BUILT BY ISSUE 2207 (was: open, not built, recommendation `build`, second batch): a Shift-wheel notch and an arrow
   key write a line in the session log**, as a zoom notch does, so that a session with pans is
   given again onto its own windows (the second reader's `p4.tcl`: 0.015 % away after nine
   gestures). The pan's line is another item's (issue 2141, Open 5).
7. **BUILT BY ISSUE 2274 (was: open, not built, recommendation `build`, together with Open 5): the `Log X`
   strip when the other strips go left of the data.** Two roads to one state: the keys' and
   the wheel's steps here (a `Log X` strip that was with the pointed strip is left behind when
   the whole window goes left of the lowest time, and does not rejoin by itself: the first
   closing reader's F5, row `K2187-18`), and the engine's pan in `src/draw.c` (a middle-button
   drag below zero: Open 5's measurement). A cure needs to know which strip was with the
   pointed one when it lost its place (a mark set at the step that first handed it nothing,
   dropped when its window changes by any other door): by the windows alone it cannot be told
   from a strip typed apart, and a build that guessed took a typed window with no `u` (the
   second closing reader's F1). Options: (a) as it is, `f` shows all; (b) the mark, and the
   engine's pan writes `lowest .. upper end` on a log strip. Recommended: (b).
