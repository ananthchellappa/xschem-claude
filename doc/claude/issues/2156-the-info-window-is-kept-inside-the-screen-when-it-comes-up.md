# 2156 — The `Info window` is kept inside the screen when it comes up

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=2`

Item X of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-09
(`info-window-dismiss-button-below-a-small-screen`, option `fit`; found by the rehearsal of
the tenth round's look cards). The receipt is
`doc/claude/left_1915_batch/receipts/R11-X-fix.md`; the probes and logs are in
`/home/analog/gbs15/R11/X/`. This file describes the last state.

## What a user did and saw

A loose wire on a bench, then `n`. The `Info window` came in front with the netlister's
remarks at its place `+0+400`, 90 by 24 characters. On a screen 768 pixels high its text and
its `Dismiss` button reached 108 pixels below the screen (measured again on the code before
this change, in the user's form, off screen); the window's corner or Escape closed it. At
1920x1080 the button was in view.

The cause, by proc: `infowindow` gives the window the program's own place and size once, and
the three doors that bring it up (`show_infotext` after a netlist, View > Show / Hide >
`Show ERC Info window`, the start's own line for a window that was left shown) show it there
without asking where the screen ends.

## What it does now

- **Each time the window comes up it is kept inside the screen** (`infowindow_inside`, run
  once the window is on the screen and has its size, whatever door showed it): where it
  passes an edge it is moved up just far enough, by the one rule of issues 1955 and 2155
  (`geom_inside_screen`). On the 768 screen it stands at `+0+234`, `Dismiss` 58 pixels above
  the lower edge, as every window the rule moves.
- **A place that fits is kept to the pixel**: the program's own `+0+400` on a 1920x1080
  screen, and a place you left the window at (moved to `+300+60`, dismissed, `n` again: it
  came up at `+300+60`, on both screens).
- **The program's own place has no tolerance; a place you left the window at has the
  tolerance of a saved place** (16 pixels past an edge, issue 1955).
- **The size is never changed.**
- **A window taller than the screen: `Dismiss` first.** The rule keeps the top left corner of
  a window that is larger than the screen; this window's only button is at its foot, so for
  it the rule is asked about the window's foot, and the top is what is past the edge.
- The keyboard and the stacking are as they were: nothing is raised or given the keyboard by
  this (after `Dismiss` the keyboard is on the sheet, as before).

## Limits

- The window is shown at its place and moved a moment later when it has to move (as Edit
  Properties is, issue 1955's Limits): its size in pixels is known once it is on the screen.
- A window taller than the screen has its title bar past the upper edge: it can be closed
  (`Dismiss`, Escape) and made smaller by its lower edge, not dragged by its title bar.
- Without a display the netlister's remarks go to the log, as before; nothing of this runs.
- The limits of issue 2155 hold here too (the frame is read on the main window; the user's
  own X server is not measured: there the frame reads as nothing and the task bar's height
  is kept free below a window that is moved).

## Open (the user's to decide)

1. **A place the user left the window at has the tolerance of a saved place** (16 pixels),
   the program's own place none. The alternative: no tolerance at all (a window left a few
   pixels past an edge is moved in at its next showing).
2. **Taller than the screen: the foot first**, the title bar past the upper edge. The
   alternative: make the window lower so that both are in view (issue 1955 never changes a
   size).
