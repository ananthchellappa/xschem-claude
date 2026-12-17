# 2315 — OP Analyzer: the tall tip goes above the table on a narrow screen, and no tip follows a right-click menu

**STAMP:** `v1 claim=fixed tree=87d1c663c stamped=2026-12-17 fix=taken open=2`

Item Q of the fourth batch of the twelfth round of the batch `doc/claude/left_1915_batch/`.
Built on the driver's decision of 14 December 2026 (the decisions page's entry seq 321),
under the user's standing delegation of 11 December; the user can still overrule it.
Repaired on 17 December after a second reading, on the driver's rulings of that day
(the receipt's section "Repair pass"). Receipt:
`doc/claude/left_1915_batch/receipts/R15-Q-fix.md`. Rows: `Q2315-1` to `Q2315-15`
of `tests/headless/test_opa_mismatch_sigma_2282.tcl`. Spec: `doc/claude/specs/op_analyzer.md`
(the bullet "Tips").

## What a designer did and saw before

The tip of the OP Analyzer's operating point (the table on the right) is tall: it explains
the row `sigma(dVGS)`. Since issue 2282 a tip taller than the room under the table stands
beside the window, so that it does not lie over the Design row. The window is 940 pixels
wide and the tip 422.

1. **A narrow screen.** On a screen 1366 wide there is room beside the window only when
   the window stands at the screen's left edge or at its right edge. Anywhere between, the
   tip went under the table again and lay over the Environment row's right end, the Design
   row (the `Knob` list, `Stop` and the words that answer a target) and the status line.
2. **Right after a right-click menu.** Right-click on a row, `Set sigma(dVGS) as target`:
   the answer comes up in the Design row, and with the pointer still resting on the table
   the tip came up 0.7 s after the menu had closed, over that answer where the tip had to
   go under the table.

Measured before the change in the user's form (their start line on the tree's bench
`tb_ft_test`, a copy of their settings as HOME, openbox, the display's real pointer), at
1366x768: with the window at the left edge the tip (422 x 144) stood right of the window;
at the right edge left of it (the screen has room at both edges: at the right one the
room is exact to the pixel); with the window in the middle, and in the middle at the top
of the screen, under the table over the Design row. After `Set sigma(dVGS) as target`
from the right-click menu the tip was up over the Design row, the pointer not moved; the
same after the menu was closed with Escape while the pointer rested on the table beside
it. At 1920x1080 the tip stood beside the window at all four places.

## What it does now

* **Whole on the screen, and never over the row the pointer is on.** A tip taller than
  the room under the table goes to the first of these places that holds it whole on the
  screen: beside the window (right of it, else left of it), above the table, under the
  table.
* **Above the table.** Where the screen has room for the tip on neither side of the
  window, the tip stands above the table, 3 pixels over its top, at the table's left edge
  (moved left where it would run off the screen's right edge). It then lies over the
  window's toolbar and the line under it for as long as it is up, and over nothing of the
  table or the Design row.
* **Under the table** where the screen has no room above: with the table less than the
  tip's height (and 3 pixels) under the screen's top, as it always went.
* **Moved onto the screen** where it fits neither above nor under (the taller tip of a
  mismatch corner, issue 2316, with the table 138 to 155 lines under the top of a
  768-line screen; more places at a larger font): the tip is moved up until its lower
  edge is the screen's, and then lies over the table's last lines; or down from above
  until its top is the screen's, over the table's first lines. It takes the end it covers
  less of, unless that would lay it over the row the pointer is on: then the other end.
* **No tip right after a right-click menu of the window.** When a right-click menu (on a
  row of the table, or on a field) closes, by a click on one of its entries, by Escape, by
  a key or by a click beside it, the control the pointer rests on gets no tip from that.
  The tip comes again when the pointer has left that control and come back. Nothing else
  is held back: the lists of the corner box, the target box and the knob box keep their
  tips as they were, and a pointer that comes to a control after the menu has gone gets
  that control's tip.

Measured after the repair in the user's form (real pointer, buttons and keys on a private
Xvfb with openbox; the receipt has the table), at 1366x768, 1024x768 and 1920x1080:
at 1366x768 the plain tip (422 x 144) stands right of the window at the left edge, left
of it at the right edge, above the table in the middle (from 608,102 to 1030,246) and
under the table with the window at the top of the screen. The tip of a mismatch corner
(422 x 212) stands above the table in the middle; with the window's title bar 145 lines
down, where it fits neither above nor under, it stands from 608,556 to 1030,768: whole on
the screen, over the table's last 5 lines and the rows under the table (before the repair
its end was 8 lines off the screen); with the pointer on the table's last line it stands
from 608,0 to 1030,212 instead. With the font button pressed once and twice (tips
472 x 236 and 520 x 248) it is whole on the screen at every place tried (5 and 36 lines
off before). At 1024x768 no side has room anywhere: above the table, and in that band
moved onto the screen the same way. At 1920x1080 the tip stands beside the window at
every place; with the window widened to 1270 by a drag of its right edge and put in the
middle, above the table. After each of ten endings of the two right-click menus no tip
came from the menu and the next wanted tip came; after a click left of the window the
tip comes as soon as the pointer is back on the table; the three boxes' own tips come
back after their lists close.

## Limits

* Above the table the tip lies over the buttons `Mark` and `Apply to sheet` and over the
  info line (which names the corner) while it is up: 8 s at most, or until the pointer
  leaves the table. The buttons can still be reached: the tip goes when the pointer moves
  off the table.
* Moved onto the screen, the tip lies over lines of the table, at one end of it: never
  over the row the pointer is on.
* **A tip taller than half the screen** (less 3 pixels) can lie over the pointer's row at
  both ends. It then goes sideways off the pointer, 16 pixels right of it or else left of
  it, and may lie over that row beside the pointer; where the screen is narrower than the
  tip's width and 16 pixels on both sides of the pointer it lies over the pointer. The
  tip of a mismatch corner is 212 pixels high at the standard font, 236 and 248 with the
  font button pressed once and twice: that is a screen of fewer than 430, 478 and 502
  lines. A tip taller than the screen has its top on the screen's and its end off it.
* **After a right-click menu closed, a tip does not come for half a second** for the
  control the pointer was on when the menu went (`opaw::tip_menu_wait`): the pointer taken
  off that control and brought back within the half second gets no tip; once more gets it.
  After that the tip comes when the pointer has left the control and come back, not when
  it only moves inside the control (the table is one control).
* **After a pick in the list of the corner box**, which opens upward over the table, the
  pointer is on the table and the table's tall tip comes up, as before this issue: the
  list is no right-click menu of the window.
* Measured on X11 (Xvfb with openbox, Tk 8.6), where a closing menu brings the control
  under it one arrival of the plain kind when the pointer was on the menu, and two or
  three of the grab-ended kind when the pointer was beside it. Not measured on Windows,
  where the menu is waited for and the window is not told that it was up: the tip then
  behaves as before this issue.

## Open (the user's to decide; the receipt has each as a card)

1. Which arrival counts as "right after a menu": ruled by the driver on 17 December as the
   window's own right-click menus alone (built). The other way, every arrival that ends a
   grab, took the tips of the three boxes' lists away as well.
2. Above the table the tip lies over the toolbar and the info line: ruled to stand. The
   other place with room on a narrow screen would be over the Device column and the
   picture, left of the table.
