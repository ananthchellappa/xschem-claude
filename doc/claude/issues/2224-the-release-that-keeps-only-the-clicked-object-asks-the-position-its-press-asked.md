# 2224 — The release that keeps only the clicked object asks the position its press asked

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-12 fix=taken open=1`

Item NB of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`
(card N8; issue 2162, Open 2 and its Limits line "The release in the Cadence profile that
keeps only the clicked object of a larger selection"). Receipt:
`doc/claude/left_1915_batch/receipts/R12-NB-fix.md`.

## What a designer did and saw

With the Cadence-style keys (`cadence_compat 1`) and several objects selected, a plain click
on one of them keeps that object selected alone: the press does nothing yet (a drag would
move the whole selection), and the release drops the others.

The release looked for "the clicked object" at the pointer SNAPPED to the grid, whether or
not a crosshair is drawn. With a crosshair that stands for the pointer that is where the press
looked. WITHOUT one the press had taken its object under the tip of the arrow, so in a
session without the crosshair (`draw_crosshair 0`, or a small crosshair with
`use_cursor_for_selection 0`):

- the arrow on one selected object and its snap point on another selected object: the click
  kept the OTHER one;
- the arrow on a selected object and its snap point on nothing: the click kept the whole
  selection as it was.

Staged first in the suite, on two wires 4 units apart and a wire between two grid rows (rows
S1, S2, S7, S8: red on the code before). Measured in the user's form (the bench `tb_bandgap`
as the start line shows it on a 1366x768 screen, the Cadence-style settings with
`draw_crosshair 0`, the pointer on every fifth pixel; the probe and its logs are named in the
receipt): at 424 places the arrow is on an object and its snap point is on another object or
on nothing. With both objects selected, a click on the arrow's object did not keep it alone
at 153 of 153 places; with the snap point on nothing (the arrow's object and a far one
selected), at 254 of 267.

## What it does now

The release asks `action_pos()` (`handle_button_release()`, `src/callback.c`), the position
its press asked:

- with a crosshair that stands for the pointer, the crosshair's place, as before: nothing
  changes in such a session (rows S5, S6);
- without one, the tip of the arrow: the object under the arrow is kept alone (rows S1, S2,
  S7, S8). Where the arrow and its snap point are on the same object, and where the arrow is
  on nothing, the click does what it did (rows S3, S4).

The same bench after the change: 0 of 153 and 0 of 267; at 897 control places where the arrow
and its snap point are on one object the click keeps that object, before and after; and with
the crosshair on (the user's own settings) the same clicks at the 424 places leave what they
left before, place by place.

This is what makes the sentence of issue 2162 true at the release: "Without such a crosshair
everything reads the arrow, as before."

## Limits

- **The click's line in the session log carries the SNAPPED place, with or without a
  crosshair** (`log_action_stash_select_at()`; older, the session log's own ground, not
  changed here). With a crosshair that is the place the click read, and the line run again
  selects the object the session kept (row L1). Without one it is not: where the arrow's
  object lies between snap points the line names the grid point beside it, as the line of
  every plain click in such a session does, and a replay can keep another object or none
  (row L2 stated that line as a limit; Open 1). Measured on the bench without a crosshair:
  the session removed a wire, and its log given again removed the block the wire's snap point
  lies on. **That limit is gone since item RB of the same batch (issue 2225):** the line names
  the place the click read, and row L2 now holds that the log given again selects the object
  the session kept.
  Before this change the release kept the object at the snap point, so its line agreed with
  what the session had kept there.
- **With a crosshair, a pointer that moved a pixel or two while the button was down** (under
  the drag threshold) can be nearest another snap point at the release than at the press: the
  release then looks at that other snap point, as before. The two other places where a
  release selects again ask the place of the press (issue 2162). This one does not: other
  clicks than a plain press come to this release too (a click of the net highlight mode, of
  the deselect mode: read in the code, not staged), and they keep no press place (Open 2).

## Open (the user's to decide)

1. **Built** (it was: the session log's click line in a session without the crosshair names
   the snapped place; finding F6 of the first batch's item N2). The line names the place the
   click read (the arrow's, with no crosshair): item RB of the same batch built it (issue
   2225), for every click's line in such a session. Row L2 turned at the join of the two
   items: the release's line given again selects the object the session kept.
2. **The release after a pointer that crossed a snap point under the drag threshold, with a
   crosshair** (Limits). Not built: the card says that with a crosshair nothing changes.

## Suite

`tests/headless/test_hover_pin_release_2223.tcl`, registered in both lists of
`tests/run_regression.tcl`. Rows `NB2224-`: S (both arms: the release without a crosshair,
with one, with a small one that does not stand for the pointer, with four objects selected),
L (`--logdir`: the release's line in the session log).
