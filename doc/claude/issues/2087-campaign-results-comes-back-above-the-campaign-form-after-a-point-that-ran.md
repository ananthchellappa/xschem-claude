# 2087 — After a point that ran, Campaign Results comes back above the Campaign form

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=3`

Item W of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`campaign-form-covers-the-line-above-the-table-while-a-point-runs-and-after-it` -> `after`:
"After a point that ran, Campaign Results comes back above the form. No `Stop` is live then, as
after a press that ran no point; while the point runs the form stays in front"; first written
down in issue 2018, Limits). The receipt is `doc/claude/left_1915_batch/receipts/R10-W-fix.md`;
probes and logs are in `/home/analog/gbs15/R10/W/`.

## What a user did and saw

The Campaign form is open, Campaign Results is open, and Campaign Results lies over the form's
`Stop` button. `Re-run Point` is pressed in Campaign Results. The press brings the form above
Campaign Results, so that the form's `Stop` is in reach while the point runs (issue 1965; the
user confirmed it). When the point had ended the form stayed there: the line above the table,
which says how the point ended (`The run written <date>: 2 of 2 points ran, 0 failed.`), and
the buttons `Re-run Point` and `Close` lay under the form until Campaign Results was clicked.

Measured in the user's form (their start line on a scratch workarea, a copy of their settings and
window places, a real campaign of two points) before the change: at 1366x768, with one
measurement in the table, the form covered the line above the table while the point ran and
after it, and covered `Re-run Point` and `Close`. With no measurement the table is narrower,
Campaign Results does not reach the form's `Stop`, and the form never comes above it; at
1920x1080 the two windows' places leave `Stop` free too. So the card's case is the small screen
with a table that has a measurement column.

## What it does now

- **While the point runs** nothing is changed: where Campaign Results lies over the form's
  `Stop`, the form is the upper one and `Stop` is live; the status reads `Running` (row
  W2087-A1, read while the simulator runs).
- **When the point has ended**, Campaign Results is put back above the form. No window lies
  over the line above the table (read by the windows' rectangles), the line reads the table's
  own line, `Re-run Point` and `Close` are in view, and the keyboard is where it was (row
  W2087-A1). The same after a point that was stopped: the line then counts the stopped point
  (`... 1 of 2 points ran, 0 failed, 1 stopped while it ran (shown as -).`, row W2087-A2).
- **Above the form, and above nothing else.** A window brought in front while the point ran
  (the schematic window, clicked to go on working) stays in front of both when the point has
  ended; the pointer's place on the sheet is not covered and the keyboard stays on the sheet
  (row W2087-A6). With the two windows side by side, the form covering nothing of Campaign
  Results, nothing moves at all (row W2087-A7).
- A form that is minimized stays minimized, and so does a minimized Campaign Results (rows
  W2087-A3 and W2087-A4).
- **A later raise is the user's.** A click on the form brings it in front again and it stays
  there (row W2087-A5). No rule holds Campaign Results above another window: it is raised
  once, when the point ends.

Measured under the window manager openbox at 1920x1080 and at 1366x768 (the suite prints the
window manager and the screen in a `note:` line; with no window manager live its rows print
`skip:`), and in the user's form at both sizes after the change.

## The cause

`ase::ui::campres_rerun` raised the form through `ase::ui::campres_front` at the press and
had no step for the end of a point that ran. It now ends with `ase::ui::campres_above_form`:
a plain raise of Campaign Results, made only when the form is above it AND covers a part of
it AND no window but the form and the session window lies above it. A plain raise brings a
window in front of every window; under those three tests it moves nothing but the two.

## Limits

- Once, when the point ends: a window the user brings over Campaign Results afterwards stays
  over it.
- **With another window brought in front meanwhile, the form still covers the line** above
  the table when the point has ended, until Campaign Results is clicked (as before this
  issue): nothing is moved under a window the user works in.
- Where the two windows overlap, the form's own line, its `Stop` and its `Run Campaign` are
  under Campaign Results after the point, until the form is clicked (the cost issue 2018
  names for the press that ran no point).
- While the point runs the line above the table (the way to stop the point, and the way-home
  words in front of it when the press was made from inside a block) is still under the form
  where the form is the upper one: the card's other option (`clear`) was not chosen.
- The press that ran no point (issue 2018) is as it was: there Campaign Results comes in
  front by a plain raise whenever the form is above it. A point that did NOT start (its
  folder cannot be written) is such a press: Campaign Results is above the form afterwards
  by that raise, this issue's own is not asked, and the line above the table is the point's
  sentence (`ase: point shard-0001 of the campaign did not start: the point's folder ...
  cannot be written: make it writable`, issues 2057 and 2058); in the table's file the
  pressed row is the one of a point that did not start and the other rows' lines are what
  they were (row W2087-A9, the join with issues 2056 to 2058).
- The line over the status bar of the session window can lie under the two windows (the card
  `line-over-the-status-bar-behind-the-campaign-windows-at-1366x768` was left by the user).

## Open (the user's to decide)

1. **After a point that was stopped, Campaign Results comes back above the form too.** The
   card says "after a point that ran"; a stopped point ran and no `Stop` is live after it, so
   the same rule was taken. Its cost: the `Stop` that was just pressed in the form is under
   Campaign Results then, where the two overlap. The other way: leave the form in front after
   a stop (its own line says `stopped after 1 of 2 — 0 failed, 1 stopped`).
2. **Just above the form, not in front of every window.** Built so: a window brought in front
   while the point ran stays in front. The other way: Campaign Results in front of every
   window when the point ends.
3. **A look is owed**: driven off screen in the user's form; the user's own eyes on their own
   screen have not seen it.

## Tests

`tests/headless/test_ase_campres_above_form_after_point_2087.tcl` (registered in `dcases`:
windows and a stacking order need a display and a window manager; without a display it prints a
`skip:` line). The tip-of-the-day question is `campres-above-form-after-point`. Rows W2087-A9 and W2087-A10
are the join with issues 2056 to 2058 of the same round: a point that did not start (above), and the
press at which the Command window is told that cells of the other row read `-` because a
measurement's definition changed: that sentence brings no window forward, so Campaign Results
still comes back above the form.
