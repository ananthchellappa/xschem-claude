# Crew C, verify — one-axis zoom with the pointer in the graph (issue 1910)

Agent: verify. Clock: 2026-12-04, 23:33 to about 23:55. Clone `/home/analog/gopa` (nothing
written there but this file), base build `/home/analog/gb07` (run, not edited). Probes,
logs and the two runners: `/home/analog/gbs/C/verify/` (`lib.tcl` holds the suite's own
helper procs, so both trees are driven the same way; `run.sh <base|clone|copy> <probe>`
writes `logs/<probe>.<tree>.log`; every probe line starts with `P:`). The throwaway copy
`/home/analog/gopax` was gone when I started; I made it again (`df -h /mnt/c` read first:
194 G free) and left it in place with `src/wave_viewer.tcl` equal to the clone's. Load
average 10 to 13 during the runs. Everything ran on a private Xvfb or without a display.

No blocker. One should, the rest notes. The stage's promise held in every measurement.

## 1. Before and after (`p1_before_after.tcl`)

One probe, both trees, the same starting state before every gesture (two strips, one
subwindow, X 0..1, Y 0.1..2.6): eight chords (plain, Shift, Ctrl, Ctrl-Shift, Alt-Shift,
Ctrl-Alt-Shift, Alt, Ctrl-Alt), three places (plot area at pixel 348,615; the X numbers at
348,689; the Y numbers at 106,615), both spellings, both directions: 96 gestures, the
windows of every strip printed after each.

Base, in the plot area: Ctrl-Shift-wheel up gave `{0.04996 0.84996 0.1 2.6} {0.04996
0.84996 0.2253 2.2253}`, the same text as Ctrl-wheel there (X of both strips and Y of the
pointed one). Alt-Shift-wheel up gave `{0.05 1.05 0.1 2.6} {0.05 1.05 0.1 2.6}`, the
Shift-wheel pan.

Clone, in the plot area: Ctrl-Shift-wheel up gave X `0.049962836988222015
0.84996283698822206` on both strips and Y `0.1 2.6` on both; the X under the pointer was
0.2498141849411101 before and after. Alt-Shift-wheel up gave strip 1 Y `0.22531248247368973
2.2253124824736896`, strip 0 and every X untouched; the Y under the pointer was
0.7265624123684487 before and 0.7265624123684489 after. Ctrl-Alt-Shift left every window
as it was.

Base against clone, line by line: 64 gesture lines are identical text (plain, Shift, Ctrl,
Alt and Ctrl-Alt in the three places, 60 lines, and Ctrl-Shift over the X numbers, 4
lines, which was X only before). The 32 that differ are the three chords: Ctrl-Shift in
the plot area and over the Y numbers, Alt-Shift and Ctrl-Alt-Shift in the three places.

## 2. The suite, and each guard taken out

`test_wave_wheel_axis_1910` in the clone through `run_suites.sh`: without a display PASS,
18 checks, one `skip:` line; on the display arm PASS, 88 checks.

`guards.py` wrote one mutation at a time into the copy and ran the suite there on the
display arm (which runs the WAP rows too). Log per mutation in `guards/`, one line each in
`guards/SUMMARY`. Every one turned rows red:

| taken out | red rows |
|---|---|
| the block that takes the strip from the event's pixel | WAP1, WAP2, WA10, WA18 |
| its "a pixel was given" test | WAP3 |
| its "a strip was found" test | WAP3 |
| the `return` after the zoom | 27 checks, in rows WAP1 to WA19 |
| the word `x` (Ctrl-Shift zooms both axes) | WAP1, WAP3, WA3 to WA6, WA10, WA11, WA14, WA16 to WA18 |
| the word `y` | WAP2, WAP3, WA7 to WA11, WA15, WA17, WA19 |
| the two words swapped | 37 checks, in rows WAP1 to WA19 |
| `altshift` out of the test at the head | WAP2, WAP3, WA7 to WA11, WA15, WA17, WA19 |
| `ctrlshift` out of the test at the head | WAP1, WAP3, WA3 to WA6, WA10, WA11, WA14, WA16 to WA18 |
| bind Ctrl-Shift-Button-4 | WAP6, WA3, WA4, WA5, WA10, WA14, WA16, WA17, WA18, WA20 |
| bind Ctrl-Shift-Button-5 | WAP6, WA5, WA20 |
| bind Alt-Shift-Button-4 | WAP6, WA7, WA8, WA10, WA11, WA15, WA17, WA19, WA20 |
| bind Alt-Shift-Button-5 | WAP6, WA8, WA20 |
| bind Ctrl-Shift-MouseWheel | WAP7, WA6, WA20 |
| bind Alt-Shift-MouseWheel | WAP7, WA9, WA20 |
| each of the three Ctrl-Alt-Shift binds, one at a time | WAP8, WA12, WA20 |
| the `break` of Ctrl-Shift-Button-5 | WAP6 only |
| the `break` of Alt-Shift-Button-4 | WAP6 only |
| the sign of the delta, Ctrl-Shift-MouseWheel | WAP7, WA6 |
| the sign of the delta, Alt-Shift-MouseWheel | WAP7, WA9 |

No guard is without a row. The two `break` rows are held by the row that reads the bind's
text, not by a row that sees an effect (finding 5).

## 3. Suites that name a changed proc

In the clone, one at a time, `run_suites.sh` (`run_suites_v.sh`, `suites/SUMMARY`).

`test_wave_grid` first: without a display PASS 508, display PASS 762.
`test_wave_wheel_axis_1910`: 18 and 88, above. `test_wave_viewer`: display PASS 536,
without PASS 59. `test_wave_axis_zoom`: without PASS 200; display FAIL, 1 red of 370, row
CV2c, the same row with the same text on the base build (the fix agent's
`/home/analog/gbs/C/base_axis_zoom_disp.log`): it is the known defect seen through
Ctrl-wheel over the Y numbers. `test_wave_trace_menu`: display PASS 407, without PASS 71.
`test_wave_sigbrowser`: without PASS 154, display PASS 373. `test_wave_sigbrowser_keys`:
display FAIL 3 red of 49 (BK22, BK29, BK31), without a display FAIL 1 red of 25 (BK22);
the same rows are red on the base build on both arms (the fix agent's display log, and
`suites/base.test_wave_sigbrowser_keys.nogui.log` of this pass). `test_wave_empty_strips`:
display PASS 98, without PASS 28. `test_wave_clear_all`: display PASS 76, without PASS 3.
`test_wave_hilight`: display PASS 196, without PASS 139.

No red was a timing row, so nothing was run a second time. Not run: `test_wave_markers`
(names `strip_bindings`; CLAUDE.md records its timeout, issue 1488).

## 4. The attack

What held, with the probe:

- Lock and NumLock (`p2a_places.tcl`): state bits 2, 16 and both, on Ctrl-Shift, Alt-Shift
  and Ctrl-Alt-Shift, both spellings: 18 cases, each the same windows as the bare chord.
- `<MouseWheel>` deltas 120, -120, 0, 1, -1, -360, 240: the sign decides, the size does
  not, and 0 zooms out. The same for Ctrl-wheel on the base build (finding 6).
- A train of modifier KeyPress events (Shift_L, Control_L, Alt_L, four each, with the
  states a held chord gives): the windows do not move, the chord after it gives the same
  window as the chord alone, no background error. Synthetic events, not a keyboard.
- The Signal Browser shown (`p2d_browser_cursor.tcl`): 37 mapped widgets other than the
  canvas (32 of the browser: the tree, its scrollbars, the paned window, the search row)
  took the three chords in both spellings; the strips' windows changed after none. The tab
  bar with two tabs (`p2c_windows.tcl`): its frame, the two tab buttons and the add button
  took them; no window changed and the tab did not switch.
- A viewer with no results: no error, one strip (finding 7 for what the chord does there).
- Two viewers: the chord in one, the last pointer motion having been in the other, zooms
  the one under the event and leaves the other byte for byte, both ways round.
- Right after a tab switch with no pointer motion: Ctrl-Shift in strip 1 zoomed both
  strips of that tab, X under the pointer 0.2498141849411101 before and after; Alt-Shift
  zoomed strip 1 alone, Y under the pointer equal to 16 digits; the other tab's windows
  were the same text afterwards.
- Two subwindows (side by side), X shared off and on: Ctrl-Shift in a strip of subwindow 1
  changes its two strips and not subwindow 2, and the other way round, and each result is
  the same text as Ctrl-wheel over the X numbers under that pixel. Alt-Shift changes the
  one strip.
- Logarithmic axes (`p2e_stress.tcl`): 40 steps in, 80 out, 40 in at one pixel, on log X
  with Ctrl-Shift and on log Y with Alt-Shift: every window finite, no step moved the
  value under the pointer by a pixel, the log tokens kept, the window back where it
  started to 12 digits. Linear X with Ctrl-Shift: the same, 160 steps.
- A viewer squeezed to 420 by 209 pixels (the plot box of strip 1 is 20 pixels high): 24
  steps of each chord, none moved the value by a pixel. The viewer has no scrolling of
  strips (they tile the canvas), so "a strip scrolled half out of view" does not exist;
  this is the nearest state.
- A drag held (`p2b_drags.tcl`, `p2d_browser_cursor.tcl`). Middle-button pan: the chord
  zooms at the pointer and the pan goes on from the zoomed window (40 more pixels moved the
  window by 40 pixels' worth of the new width), release ends it, with Ctrl-Shift held to
  the release too. Cursor A dragged: the chord zooms, the cursor keeps its value, the next
  motion puts it under the pointer (0.555847, the data X of that pixel), a clean release
  frees it. Strip handle dragged: the chord zooms the strip under the pointer, the release
  completes the reorder. Each is what Ctrl-wheel does in the same place on the base build.
- Undo and the action log: finding 8 and 9, the same on both trees.

Findings:

1. **should** — `p4_release_with_shift.tcl` (no wheel in it), also seen in `p2b` and
   `p2d`. A button-1 drag released while Shift or Alt is still down is not ended: the
   viewer binds `<Shift-ButtonRelease-1>` and `<Alt-ButtonRelease-1>` to `{break}`
   (`wviewer::strip_bindings`). A cursor stays grabbed, and the next plain press 250
   pixels away followed by a 40 pixel drag made the cursor jump there (0.541324 to
   0.800674). A strip reorder is not done (the order stayed) and `drag_active` stays 1
   until the next click. With no key or with Ctrl held both end cleanly. It is on the base
   build with the same numbers, so the change did not make it. It is graded should and not
   note because both new chords contain Shift and one contains Alt, where the old one-axis
   gesture (Ctrl-wheel over the numbers) contained neither: a user who turns the wheel
   during a drag and lets the button go before the keys now walks into it. The cure is in
   those release binds, not in the wheel.
2. **note, a decision** — `p2a_places.tcl`, lines `legend:`. Over the legend (pixel
   10,362, top left of strip 1, outside its plot box) the chords act: Ctrl-Shift gave X
   0..0.8 on both strips, Alt-Shift gave strip 1 Y 0.6..2.6, each anchored at the edge of
   the plot box nearest the pointer. The plain wheel, Shift-wheel and Ctrl-wheel act there
   too, on both trees. The legend is drawn in the strip, it is not a widget, and there is
   nothing behind it but its own strip. The stage text says "anywhere in a strip, the plot
   area and its margins alike", which this is; my brief said nothing must happen there,
   which it is not. Making the legend dead for the wheel would be a new rule for all five
   gestures.
3. **note** — `p2c_windows.tcl`, lines `seam:`. Between two subwindows there is no
   divider of its own: every canvas pixel belongs to a strip (no pixel in no strip among
   the canvas sampled every 6 by 2 pixels, with one subwindow and with two). At the seam
   (x 555) the pixels up to 555 zoom the left subwindow and from 556 the right one, for
   Ctrl-wheel on both trees as for the chords.
4. **note** — the fallback row WAP3 holds (a pixel in no strip takes the pointer mirror's
   strip) could not be reached by an event in any layout tried, for the reason in 3.
5. **note** — the `break` of the six new binds that call `wviewer::wheel_bind`: with all
   six taken out in the copy, the 96 gesture lines of `p1` are the same text as the
   clone's (`logs/p1.copy_nobreak.txt`). Nothing after the canvas takes the event today;
   only row WAP6, which reads the text, holds them.
6. **note** — a `<MouseWheel>` with delta 0 zooms out, on the two new binds as on the
   three older ones.
7. **note** — in a viewer with no results the chords zoom the empty strip's window (0 to
   10e-6, 0 to 2), as Ctrl-wheel does on the base build. Row WA1 asserts the strip count
   and the absence of an error, not this.
8. **note** — a wheel zoom is not a step of the viewer's history, on either tree:
   `wviewer::undo` after Ctrl-wheel, Ctrl-Shift-wheel or Alt-Shift-wheel answered 1 and
   took back the last plot (two strips became one), not the zoom.
9. **note** — no wheel gesture calls `wviewer::log_action`, on either tree (an execution
   trace on it counted 0 for plain, Shift, Ctrl, Ctrl-Shift and Alt-Shift).
10. **note** — Alt held during the middle-button pan stops the pan while it is held (the
    window stood still over 40 pixels of motion); the release still ends it.
11. **note** — `p2e_stress.tcl`, line `auto:`. With both strips on automatic ranges, one
    Alt-Shift step on strip 1 writes the windows drawn into the model of strip 0 as well
    (automatic became 0..1, 1..2); what it shows did not move. Ctrl-wheel over the Y
    numbers does the same on the base build.
12. **note** — no row drives a chord with other state bits set (Lock 2, NumLock 16, a held
    button 256 or 512). NumLock is normally on at a real keyboard. Tk matches them today
    (measured above); two rows would pin it.

## 5. The known defect (C-fix.md, "New defects" 1)

Reproduced with the new chord. In `p1` the suite's own starting window (Y 0.1..2.6) and
one Alt-Shift step out: the plot box went from 398..687 to 398..664 and the value under
the pointer from 0.7266 to 0.5221.

How often (`p3_defect1.tcl`, in the clone, two strips, the automatic windows written
back before each run, 20 pointer heights, 6 steps in then 6 out: 240 steps per strip; a
step counts when the value under the pointer moved by more than one pixel's worth of the
window the step ended on):

- transient, sweep `time` (a sine 0.3 to 1.5, a cosine 10 to 51 micro): 0 of 480
  Alt-Shift steps, the box never changed.
- dc, sweep `vsweep`, the same two waves: upper strip 58 of 240 (the box changed on 62),
  at 12 of the 20 heights; lower strip 84 of 240 (the box changed on 90), at 19 of the 20
  heights, and on the very first step in at 19 of 20. Worst 22.6 pixels.
- ac, sweep `frequency` (drawn on a logarithmic X): 0 of 480 Alt-Shift steps.

So it depends on the sweep's name and on where the numbers fall, not on the gesture: never
on the transient, about three steps in ten on the dc sweep.

It also stops a zoom from coming back (`p3b_roundtrip.tcl`, the dc sweep): after 6 in and
6 out at one pixel the window was not back at 6 of 20 heights on the upper strip (worst
13.1 pixels off) and at 14 of 20 on the lower (worst 5.0). Ctrl-wheel over the Y numbers
on the base build gives the same four figures. On the suite's fixture, 40 in, 80 out and
40 in at one pixel ended on the window 82.13..84.63 instead of 0.13..2.63, the trace out
of view (`p2e_stress.tcl`, 56 of 160 steps moved).

Can an X zoom step change the box: yes. On the ac sweep the upper strip's box changed
height (328 to 304 and back) on 64 of 240 Ctrl-Shift steps. The X under the pointer never
moved by a pixel, so the anchor of the gesture holds, but the Y under the pointer moved by
12.8 to 14.0 pixels on each of those 64 steps: the picture jumps vertically on an X-only zoom.
On the transient and the dc sweep, 0 of 480 each. The cause is in the same rule:
`graph_sweep0_fits` (src/draw.c) tests the sweep's name against the first X number as well
as against the bottom Y number, and an X zoom moves the first X number. Not cured, as
asked.

## 6. Decisions that are the user's or the driver's

- Finding 1: whether the release binds are cured in this stage (they are older than it).
- Finding 2: whether the wheel is dead over the legend, for the new chords or for all.
- The four the fix agent listed stand as it wrote them; nothing here changes them.

## 7. Left, not measured

- Anything on the user's screen: Alt on the Windows X server, the Windows hot keys.
- Cursor B, the Y cursors, a marker drag and a trace dragged to another strip while the
  chord is turned; only cursor A, the strip handle and the middle-button pan were driven.
- The known defect with the Signal Browser shown or a narrower window (the transient was
  measured on a canvas 1110 pixels wide only), and with Ctrl-wheel in the plot area.
- Real key auto-repeat from a keyboard; the probe sent generated KeyPress events.
- A digital strip and a frozen range: I found neither as a state of a strip (the only
  `digital` the viewer file knows is a class of the browser's entries; the only freeze is
  of tabs), which is the fix agent's reading; finding 11 is the nearest measurement.
- `test_wave_markers`; the full regression, by rule.
- What the chords do on a graph embedded in a schematic and under `src/cadence_style_rc`:
  the fix agent's report, not measured again.

The clone holds no new stray file: the six ignored autosave files are the ones the fix
agent listed, the newest from 22:00.
