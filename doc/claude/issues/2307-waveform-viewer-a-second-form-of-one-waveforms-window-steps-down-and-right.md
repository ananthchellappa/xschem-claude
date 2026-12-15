# 2307 — Waveform Viewer: a second form of one Waveforms window steps down and right

**STAMP:** `v1 claim=fixed tree=ee873322f stamped=2026-12-15 fix=taken open=2`

Item D, part 2, of the fourth batch of the twelfth round of the batch
`doc/claude/left_1915_batch/`. The card
`two-forms-of-one-waveforms-window-on-the-same-corner` (issue 2272's Limits): its chosen
option was "nothing built in this half"; what is built here is the cure the card's own text
names as its other option ("Step each further form of one window down and right by a title
bar's height, inside the screen"). Built on the driver's recommendation, under the user's
standing delegation, open for the user on the decisions page. Receipt:
`doc/claude/left_1915_batch/receipts/R15-D-fix.md`. Suite:
`tests/headless/test_wave_second_form_steps_2307.tcl`.

## What a designer did and saw

Graph > `Axes...` is up beside the Waveforms window. Graph > `Delete...` came up on the
same corner, on top of it: the title bar of `Axes` and its `OK` were under `Delete`, and
nothing of `Axes` said that it was still there but what stuck out at its right and lower
edges.

Measured on the code before this issue, in the user's form (the bandgap bench of the test
library started with its `run.sh`, a copy of the user's settings, Tools > `Launch ASE-L`,
Session > `Load State`, `ngspice_state1`, Simulation > `Netlist and Run`), on a private
display with openbox at 1366x768, the entries invoked by their labels: `Axes` (494x257
with its frame) at 745,60; `Delete Traces / Graphs` (324x311) at 745,60 too; `Delete`
covers 65 per cent of `Axes`, and the `OK` of `Axes` is not in view.

## What it does now

A form that would come up on the corner of a form of the same Waveforms window that is up
comes up one title bar's height to the right and down of it. The forms stand as a stair:
where the steps go DOWN, the title bar of each earlier form, with its name, stays in view
above the next one, and a click on that title bar brings the earlier form forward. A first
form keeps the place issue 2272 gave it (beside its window, level with its top edge).

- The step is the height of the frame the window manager draws above a form (read off
  the form that is up; 20 pixels under openbox).
- A form that would come up within a step up and left of a form that is up steps too, to
  one step beyond that form: with `Axes` closed and opened again while only the stepped
  `Delete` is up, `Axes` comes up a step right and down of `Delete`, not on the first
  corner where it would lie over the title bar of `Delete`.
- THE FORMS BY THEIR RIGHT EDGE. With the Waveforms window in the right part of the screen
  the forms stand at its LEFT, and with a window that leaves no room at either side (one
  nearly as wide as the screen) they stand flush with the screen's right edge. In both
  places every form's right edge is on one line and their upper left corners differ by
  their widths, so the corner that is compared there is the upper RIGHT one: a form whose
  upper right corner would stand on that of a form that is up (or within a step up and
  right of it) comes up one step to the LEFT and down. The earlier form's title bar is
  free above it and its right edge stands a step out. Two forms of one width meet on both
  corners: the step is then the left corner's, to the right and down.
- Where the screen has no room for a step to the right the steps go left (the right
  corner's steps: with none to the left, right); where it has none down they go UP (see
  Limits). The form is always whole on the screen.
- Only the forms count that are up and were placed by this rule (`Axes...`, `Add
  Trace...`, `Delete...`). A form that no longer stands on the corner (one dragged away)
  leaves it free: by the rule's own numbers, not driven by hand. The question
  boxes of issue 2306 (`Close Tab?`, `Close Window?`) are tied to the window as the forms
  are, but stand over the window and not on the forms' corner: no form steps for a box,
  and a box does not step for a form.

Measured on this code in the user's form (as above), at 1366x768: `Axes` at 745,60;
`Delete` at 765,80, whole on the screen, its `OK` and `Cancel` in view; a real click on
the title bar of `Axes` brings `Axes` forward with its `OK` in view. `Delete` closed and
opened again: 765,80 again. `Axes` closed and opened again with `Delete` up: 785,100.
Every form closed, `Delete` alone: 745,60. At 1920x1080 the same steps from 1022,60:
1042,80, then 1062,100; alone 1022,60.

The forms by their right edge, measured on this code in the user's form with the
Waveforms window put in each corner, at each edge and in the middle of the screen, nearly
as large as the screen, and low on it (the entries invoked by their labels, the window
placed by a command). At 1366x768, the window (702x554 with its frame) at 654,134: `Axes`
at 160,134 and `Delete` at 310,154; opened the other way round `Delete` at 330,134 and
`Axes` at 140,154, the title bar of `Delete` free (before: `Delete` level with `Axes` at
330,134, over 66 per cent of it; the other way round `Axes` over 82 per cent of `Delete`
and over its whole title bar). The window 1328x702 at 0,0: `Axes` at 872,0, `Delete` at
1022,20, `Add Trace` at 372,40 (before: 872,0, 1042,0 and 412,0, level, one over the
other). At 1920x1080, the window at 1208,290: 714,290, then 864,310, then `Add Trace` at
214,330; the window 1882x1014 at 0,0: 1426,0, then 1576,20, then 926,40. Every form was
whole on the screen in every place at both sizes, and no place that stepped before
changed. With the window dragged by its title bar to the screen's right edge at 1366x768
(685x706 at 677,60): `Axes` at 183,60, `Delete` at 333,80, the title bar of `Axes` free
above it.

## Limits

- The second form still lies over most of the first: at 1366x768 `Delete` covers 60 per
  cent of `Axes` (65 before), and the `OK` of `Axes` is under it until `Axes` is brought
  forward by a click on its title bar or its left edge (where the forms stand by their
  right edge it is the `Cancel` of `Axes` that is under `Delete`, and its `OK` is in
  view). The step shows that the first form is there and gives it a place to click; it
  does not put the forms side by side (Open 1).
- A form that issue 2272's rule puts on another corner than the forms that are up does
  not step: with the window where it comes up, at 1366x768 `Add Trace...` (954 wide) has
  no room beside the window and comes up flush with the screen's right edge at 412,60,
  over `Axes` and `Delete` whole (at 1920x1080 at 966,60, over both too); with the window
  at the right of the screen at 1366x768 it comes up at the screen's left edge, over both.
  That place is issue 2272's (Open 2).
- A STEP UP lies over a title bar. Where the screen has no room for a step down the step
  goes up, and the new form, which comes up on top, lies over the title bar of the form
  it stepped away from, from one step in; the form is whole on the screen. It is met only
  in a band of one step of the window's height on the screen (the second form fits at the
  first one's level and not one step lower). By the rule's own numbers; not met with the
  real forms, whose heights differ (the next line).
- A WINDOW LOW ON THE SCREEN: no step. Where a form is taller than the room under the
  window's top edge, issue 2272's rule lifts it to keep it whole. Two forms of different
  heights then stand on corners more than a step apart, and the second comes up over the
  first as before: at 1366x768 with the window 702x274 at 100,468, `Axes` at 802,468 and
  `Delete` at 802,428, over 66 per cent of `Axes` and the left of its title bar.
- A form within less than a step of a form that is up (one the user dragged a few pixels)
  counts as on its corner; the new form then stands up to two steps away.
- On a screen with room for neither direction (a form as large as the screen) the forms
  meet on one corner, as before; and by the rule's own numbers a form stopped by the
  screen's lower right corner can stand less than a step from the one before it.
- With no window manager no frame is drawn; the step is then 24 pixels. Not driven there
  (the suite's rows about places say `skip:` with no window manager, as issue 2272's do).
- Not driven: the user's own screen (a Windows X server) and any window manager but
  openbox; two Waveforms windows with forms of each.

## Open

Neither is answered by the user. Each is built on the driver's recommendation, under the
user's standing delegation, open for the user on the decisions page.

1. The size of the step. Built: one title bar's height, as the card words it; the second
   form covers most of the first. The other option: the second form beside or under the
   first where the screen has room, so that neither covers the other.
2. A form with no room beside the window (`Add Trace...` at 1366x768) lies over the forms
   that are up. Built: nothing; its place is issue 2272's rule. The other option: such a
   form steps away from every form that is up, not only from one on its own corner.

## How it is checked

`tests/headless/test_wave_second_form_steps_2307.tcl`, registered in both lists, on three
arms (`--nogui`, the display, `--logdir`). Rows D2307-A (both arms): the rule's own numbers
(`wviewer::form_step_xy`) for the left corner and for the right corner (two forms, three
forms, the three widths, both orders of opening), inside the screen (A2 pins a step up
where there is no room down), where it is asked in the source. Rows D2307-R (a display
with a window manager): the Waveforms window at the right of the screen, both orders of
opening, and nearly as wide as the screen. Rows
D2307-S (a display with a window manager): the first form's place; the second form a step
away with the first form's title bar free; a third form; a form closed and opened again;
a form opened while only a stepped one is up; one form alone; a question box up while a
form is opened. Issue 2272's rows (`test_form_stays_above_2272`) stay as they were. The
tip-of-the-day question `wv-second-form-steps-down-and-right`.
