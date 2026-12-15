# 2141 — Waveform Viewer: a zoom or a pan on one strip hands its X window to the strips beside it in each strip's own scale

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=2`

Item R of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-09
(`right-button-zoom-on-a-logarithmic-strip-gives-the-linear-strip-beside-it-the-powers-as-its-window`,
option `convert`: "Hand the window over in the other strip's own scale. A zoom on one strip then
shows the same span of time or frequency on the strips beside it."; first written down as defect
card D2 of `doc/claude/left_1915_batch/receipts/R10-V-fix.md`). Receipt:
`doc/claude/left_1915_batch/receipts/R11-R-fix.md`; probes and logs in `/home/analog/gbs15/R11/R/`.

## What a user did and saw

A transient result in the Waveforms window on two or more strips, one of them set to `Log X` on
its axis menu. A zoom dragged with the right button inside the logarithmic strip: the linear
strips beside it then read a time axis of seconds below zero (the box's powers of ten, taken as
seconds) and were empty. The mirror case, a box inside a linear strip, gave the logarithmic strip
the seconds as powers (`3e-09 .. 6e-09`: one second to one second and a bit) and it was empty
too. With Graph > `Shared X Axis` on or off. `f` with the pointer on the waveforms fitted the
strips again.

The same happened at every gesture of the engine that gives one strip's X window to the strips
that share it: a pan with the middle button inside a strip, a middle-button drag under the X
axis, a drag with the left button over the X numbers (and the typed `xschem graph_axis_zoom`),
and, on graphs embedded in a schematic (a sheet, not the Waveforms window), the engine's arrow
keys and wheel.

**Why.** The two ends of an X window are stored as the values on a linear X and as their powers
of ten on a logarithmic one. The engine works a gesture out for the strip under the pointer and
writes that strip's new window onto every strip that shares its X (`graph_shares_x()`), the
numbers as they are: in the loop over the graphs of `waves_callback()` in `src/callback.c`, and in
`graph_axis_zoom()` in `src/draw.c`.

## What it does now

**Each strip is handed the same span in its own scale** by a right-button box, a middle-button
pan, a middle-button drag under the X axis and a drag over the X numbers. One of them on the
logarithmic strip leaves the linear strips on the same span of time; one on a linear strip leaves
the logarithmic strip on that span, in its powers. Strips of one scale get the numbers as before.
**Not by the wheel and the arrow keys of the Waveforms window**: those are the viewer's own and
are as they were (Open 3).
(Since issue 2187 they hand their window over too: the strip under the pointer steps, and the
others are handed its window.)

The card's steps, run as typed off screen at 1366x768 and at 1920x1080 on `test_ac` after a
transient run (a strip added with `v(out)`, `Log X` on its axis menu, a right-button drag inside
it): at 1366x768 the first strip reads 16.87 ps to 646.1 ps with its curves (it read -10.77 to
-9.19 seconds and was empty); the logarithmic strip holds the same span as the powers -10.77 to
-9.19. A drag inside the first strip then: that strip on 24.54 ns to 56.21 ns, the logarithmic
one on -7.61 to -7.25, the same span.

- One `u` after a zoom puts every strip back; `U` gives the zoom again (issue 1922). A pan is no
  undo step, as before.
- The session log's line of a zoom (`wviewer::zoom_to`) names each strip's window as that strip
  holds it, so a replay ends on the same windows. A line of a log written before this issue names
  the linear strips with the powers; it is read as it was written.
- The tenth round's rules for the X windows are untouched: a first strip whose kind the user set
  hands its window to no plain strip at a rebuild (issue 2082), a typed X on the user's own strip
  is kept (issue 2083), a logarithmic strip a plot makes for a second file takes its own X (issue
  2073).

Code: `graph_x_hand()` and `graph_rect_logx()` in `src/draw.c` (the conversion, and a graph's X
scale read off its rect; both stand after `graph_shares_x()`, their prototypes after its
prototype in `src/xschem.h`), `graph_axis_zoom()` there, and `waves_put_x()` in `src/callback.c`,
the one write of an X window in the loop of `waves_callback()`.

Issue 1930's Open 11 (a box zoom or a drag on the axis numbers in a sub-window with a logarithmic
and a linear X) and the sentence of issue 1942 on a sub-window whose strips the user put on two
scales are answered here.

## Limits

- **A strip on Log X has no place for a time of zero or less** (Open 1). Handed a span that
  begins at zero or below, the logarithmic strip keeps the window it has and nothing is said; the
  linear strips take the span. The other way, powers that no number holds (ten to the 400th)
  leave the linear strips on their window.
- **An end that is not a finite number is handed to no strip of the other scale**, in either
  direction (`inf` typed at `xschem graph_axis_zoom`). On the graph the typed door names, and on
  the graphs of its own scale, `nan`, `inf`, an empty string and a word are stored as they always
  were: that door has never refused its two numbers (older, the typed door alone).
- Two ends that differ beyond the eighth figure are stored as one number (a rect keeps eight
  figures of an end; `graph_x_hand()` tests the two ends before they are rounded). Typed alone.
- Graph > `Axes...` shows a logarithmic strip's ends raised from powers kept to eight figures, so
  after one box its eighth figure can differ from the linear strip's beside it (`7.5497453e-10`
  beside `7.5497445e-10`). Cosmetic.
- Graphs embedded in a schematic that share their X and are of two scales follow each other in
  their own scale too, at every gesture named above and at the engine's arrow keys and wheel
  (Open 2). Before, they showed the powers as values.

## Open

1. **CONFIRM (TURNED FOR THE BOX AND THE PAN BY ISSUE 2274: in the Waveforms window the strip
   begins at its result's lowest point and ends where the window ends, as at a wheel notch;
   the drags over and under the X axis and a sheet's graphs are as this says): a logarithmic
   strip handed a span that reaches zero stands still on its last
   window, upper end and all, and nothing is said.** A pan or a zoom out on a linear strip that
   crosses time zero hands the logarithmic strip beside it each motion's window while that
   window's lower end is above zero, and from the first motion that reaches zero nothing: the
   logarithmic strip stays on the window of the last motion it had a place for. Measured: a
   middle-button pan on the linear strip towards earlier times ends with the linear strips on
   -0.156 ns to 8.84 ns and the logarithmic strip on 0.42 ns to 9.42 ns (the window of the motion
   before); 400 pixels on the first strip from the whole run: linear -4.15 ns to 5.85 ns, the
   logarithmic strip still on 0.25 ns to 10 ns. So the strips disagree by their upper ends too,
   silently, until the next box or pan above zero. Before this issue the logarithmic strip was
   handed the seconds as powers and was empty. Under Graph > `Shared X Axis` the typed road to
   the same state (Graph > `Axes...`, a limit of zero or less for a linear strip beside a
   logarithmic one) is refused with a sentence; the gesture says nothing. Row `R2141-10` holds
   what is built. The other ways: (a) hand the UPPER end alone when the lower end has no place
   (the logarithmic strip keeps its lower end, and the strips agree on the right edge); (b) one
   sentence in the Command window, once per gesture.
2. **CONFIRM: the same conversion on graphs embedded in a schematic.** The engine's doors are
   shared by the Waveforms window and by graphs drawn on a sheet, so two graphs of a sheet that
   share their X and are of two scales now follow each other in their own scale at a box, a pan,
   the drags, and the engine's arrow keys and wheel (band `R2141-B`, on a sheet). Graphs of one
   scale read exactly as before. The other way: the conversion for the Waveforms window alone.
3. **BUILT BY ISSUE 2187 (was: defect, older, not built): in the Waveforms window the wheel and the arrow keys stepped each
   strip by a share of its own window, so a logarithmic and a linear strip beside each other
   drift apart.** The Waveforms window binds the wheel (Shift, Ctrl, Ctrl-Shift) and the keys
   Left and Right itself (`wviewer::wheel`, `wviewer::pan_x`, `wviewer::wheel_zoom`): the engine's
   arms cured above are never reached there. Steps: a transient of 10 ns on three strips, the
   third on `Log X`, Graph > `Shared X Axis` off; a right-button box (every strip on one span);
   then with the pointer in a strip:

   | gesture | pointer on the linear strip: the ends differ by | on the logarithmic strip |
   |---|---|---|
   | Shift-wheel, one notch (= the keys Left / Right) | 0.7 to 0.8 % | 2.1 to 2.6 % |
   | Ctrl-wheel, one notch | 3.1 to 3.6 % | 4.4 to 5.5 % |
   | Shift-wheel up, ten notches | 6.2 % | 13 % |
   | Ctrl-wheel in, ten notches | 15.5 % | 19.5 % |
   | Shift-wheel down / Ctrl-wheel out, ten notches | 17 % / another span altogether | the linear strips below zero, the logarithmic not / 95 % |

   (the measure is |a-b| / (|a|+|b|) of the worst end; the ends themselves differ by about twice
   that; probe `rv_table.tcl` in `/home/analog/gbs15/R11/Rv/`). With Shared X
   on and the plain strips first the same notches agree; with Shared X on and the FIRST strip the
   user's own kind (an AC or a noise result whose first strip is put on `Linear X`) they differ
   again: 3 % and 16 % at a Ctrl-wheel notch, up to 54 % at a Shift-wheel notch on a noise result.
   The next box, pan or drag puts the strips together again. Before this issue the same Tcl made
   the same steps. The smallest cure: in `wviewer::wheel_zoom` and `wviewer::pan_x`, when the
   sub-window holds two scales, step the POINTED strip and hand its window to the others through
   `wviewer::x_unit` (the call Shared X already makes); strips of one scale and Shared X on stay
   as now, and the undo step of a Ctrl-wheel notch and its burst are kept (issue 1917). When it
   is built the tip `wv-zoom-on-log-strip-other-strips` loses its sentence on the wheel.
   Recommended: build.
   **Built by issue 2187** (the twelfth round, item K; the user's answer of 2026-12-10: `build`).
   No longer open here.
4. **BUILT BY ISSUE 2207 (was: defect, older, not built): a middle-button drag under the X axis of a logarithmic strip of a
   transient that starts at time zero empties it.** The engine reads the first time, zero, as ten
   to the minus 35th and places the window among very small powers: from the whole run and from
   a zoomed window alike (measured from a box on 0.91 ns to 3.3 ns: the strip lands on the
   powers -22.79 to -22.23). The linear strips beside it now show the same span as that strip,
   whatever it is. The same drag under a LINEAR strip moves every strip together on a real span
   (row `R2141-9`), and so does the drag under a logarithmic strip of an AC result. Recommended:
   build (the drag takes the strip's shown window, not the data's first point).
5. **BUILT BY ISSUE 2207 (was: defect, older, not built): a pan writes no line in the session log.** A middle-button pan in
   a plot, a middle-button drag under the X axis and a Shift-wheel pan move the X windows and
   write nothing a replay could give again; a box and a Ctrl-wheel zoom write `wviewer::zoom_to`.
   A log replayed after a pan ends on other windows than the session did. Recommended: build
   (one `wviewer::zoom_to` line at the release, as the box writes; no undo step, as now).
