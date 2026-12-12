# 2142 — Waveform Viewer: Graph > `Axes...` and Graph > `Add Trace...` open on the strip worked on last

**STAMP:** `v1 claim=fixed tree=de3d4feaf stamped=2026-12-10 fix=taken open=1`

Item R of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-09
(`graph-axes-form-opens-on-the-first-strip-whatever-strip-was-clicked-last`, option `last`:
"`Axes...` opens on the strip you worked on last, as `Add Trace` does. Small: the form takes the
strip its sibling form already takes. The box `Graph:` stays, so another strip is one pick
away."; found by the rehearsal of the tenth round's look cards). Receipt:
`doc/claude/left_1915_batch/receipts/R11-R-fix.md`; probes and logs in `/home/analog/gbs15/R11/R/`.

## What a user did and saw

In the Waveforms window: Graph > `Add Graph`, Graph > `Add Trace...`, `v(out)`, `OK`, a right-click
on the X axis of the new strip, `Log X`, then Graph > `Axes...`. The form opened with its box
`Graph:` on `0`, the first strip. The form writes to the strip its box names, so a range typed
without a look at the box landed on the first strip. The form `Add Trace` in the same state opened
on the new strip.

**Why.** `wviewer::axes_dialog` set its box to `0`; `wviewer::add_trace_dialog` set its box to the
last strip of the stack, whatever strip the hand was on.

## What it does now

**Both forms open on the strip worked on last**, one answer for the two: `wviewer::form_strip`.
A strip is worked on by

- a press of the left, the right or the middle button in it (`wviewer::strip_drag_press`,
  `wviewer::btn3_filter`, `wviewer::btn2_filter`): a click, a box zoom, a pan, a context menu;
- a wheel notch over it, or an arrow key with the pointer over it (`wviewer::wheel`);
- its axis menu, posted by a right-click on its numbers (`wviewer::axis_menu_post`);
- being made: Graph > `Add Graph` (`wviewer::add_graph`) and Graph > `New SubWin`
  (`wviewer::new_subwin`).

**With no such strip the forms open on the last strip of the stack**: a viewer just opened or
plotted into, and after a tab switch. That is where `Add Trace...` opened before.

- In the steps above `Axes...` opens on the new strip, with that strip's fields and its `Log X`
  tick, and a range typed there lands on it. Run as typed off screen at 1366x768: the box reads
  `1`, the new strip, of `0 1`, with `Log X` ticked; the form's buttons are in view.
- After a box zoom, a click, a pan, a wheel notch or an axis menu on the FIRST of three strips,
  both forms open on the first strip (before this issue `Axes...` did and `Add Trace...` opened on
  the third).
- The box `Graph:` stays: another strip is one pick away, and OK writes to the strip the box names.
- The record (`wviewer::worked_strip`, written by `wviewer::strip_worked`) is one per Waveforms
  window. It follows its strip through a delete of another strip (`wviewer::delete_items`) and a
  reorder (`wviewer::move_strip`); it goes when its own strip is deleted and at a tab switch
  (`wviewer::tab_drop_transients`); and it answers only while the stack has the count of strips it
  was taken in, so a change it does not know (a split, a closed sub-window, a plot that makes
  strips, an undo that changes the count) leaves no record rather than an index that may name
  another strip. The box never names a strip that is gone.
- It is not the marked (target) strip: only a left press moves the mark, and a designer who zooms
  a strip with the right button and opens `Axes...` means the strip zoomed.
- Nothing of it is logged or saved: the session log's lines of both forms name the strip they
  wrote to (`wviewer::axes_apply`, `wviewer::add_trace`), so a replay does not rest on where a
  form opened; a line written before this issue is read as it was.
- In a tab of several sub-windows the strip Graph > `Add Graph` made (the bottom of the target's
  sub-window) is the strip both forms open on, not the last strip of the tab.

## Limits

- **After a tab switch, and after a change of the count of strips the record does not know, the
  forms open on the last strip of the stack** until a strip is worked on again: after `u` takes an
  added strip away, after Split Strip, after a sub-window is closed, after a plot from ASE-L or
  the browser that makes strips.
- A change that keeps the count but moves strips other than by a drag of a strip (an undo of a
  reorder) leaves the record on the index it had: the form can open one strip off; the box says
  which.
- A left press with Shift, Ctrl or Alt held and a middle press with Ctrl or Alt held go to other
  arms of the engine and are not counted as work on a strip; neither is a typed command
  (`wviewer::set_target_strip`, `wviewer::set_axis_scale`): the record follows the hand, not a
  script. An arrow key with the pointer in no strip counts for the first strip, the one the key
  acts on.
- The form's size and its buttons are as before: nothing was added to it.

## Open

1. **CONFIRM: which strip "the strip you worked on last" is.** Built: the strip last pressed with
   any button, wheeled over, whose axis menu was posted, or made; with none, the last strip of
   the stack. `Add Trace...` follows the same rule, so after work on an upper strip it opens there
   too (before: always on the last strip of the stack). The other ways: `stack` (both forms on the
   last strip of the stack whatever was worked on: what `Add Trace...` did before) and `first`
   for `Axes...` (as before the round).
2. **BUILT BY ISSUE 2207 (was: defect, older, not built): Graph > `Axes...` left up while its strip is deleted answers OK
   with `no such graph '2'`.** The form is modeless. Three strips, `Axes...` (it opens on a strip,
   say `2`), that strip deleted, a range typed, `OK`: the form stays up and reads
   `no such graph '2'`; no strip changes, no background error. The same before this issue with `2`
   picked in the box; now the form opens by itself on the strip a designer adds and deletes. The
   sentence is the engine's word and names no cure. The smallest cure: when a strip goes, a form
   that names it moves its box to a strip there is (or closes), and the sentence says "that strip
   was deleted: pick another in `Graph:`". Recommended: build.
3. **BUILT BY ISSUE 2207 (was: defect, older, not built): the `Axes...` form dragged shorter by hand cuts its buttons.** At
   1366x768 the form opens at 492x232 with `OK` and `Cancel` in view; dragged 60 pixels shorter it
   cuts them. The same before this issue (nothing was added to the form). The cure is the one the
   other forms of the round took: a smallest size that keeps the buttons in view. Recommended:
   build.
