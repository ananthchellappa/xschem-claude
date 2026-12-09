# 2085 — Waveform Viewer: after a zoom, a Ctrl-R onto another analysis and `u`, the transient stood on a logarithmic X

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=3`

Item V of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`two-u-after-a-zoom-and-a-ctrl-r-leave-the-transient-on-a-logarithmic-x`, option `both`: "No
`u` leaves the result in view on the X kind of another analysis. Where a `u` would put back a
strip's kind of before a Ctrl-R onto another analysis, the strip takes the kind of the result in
view: the transient stays on a linear X at the first `u` and at the second. That changes the
first `u`, which is older."; the rehearsal of the ninth round's look cards, finding F2). Receipt:
`doc/claude/left_1915_batch/receipts/R10-V-fix.md`.

## What a user did and saw

Two strips over an AC result (the plot button `~`), a zoom by a right-button drag, then Results >
`Select…` of a saved transient and Ctrl-R on the waveforms: the whole transient on a linear X.
Then `u`, twice. The first `u` took the zoom back, and every strip went to a logarithmic X over
the transient, `X -12 .. -7`: decades of time. The second `u` took the plot back and the strip
stayed on that logarithmic X.

**Why.** A step of the undo history holds the strips as they were when it was taken, their X
kind with them. The step of before the zoom held the AC plot's logarithmic strips; put back over
the transient, they drew it on that axis. The second `u` takes the step of a run's own plot,
which keeps the kind the strips on screen have (`wviewer::replace_step_kind`), and the screen
was logarithmic by then.

## What it does now

**At the load that brings the waveforms to another analysis, the steps of the undo history
follow with the strips.** A strip of a step that would come back on the other analysis' X kind
takes the kind of the result in view and an automatic X (the whole range), by the one rule the
strips on screen follow by (`wviewer::strips_follow`); a window the step held beside its strips
for such a strip (a box zoom, in the other unit) is left out. Both lists follow, so `U` holds as
`u` does. In the card's steps the first `u` shows the transient on its linear X, the whole run,
and the viewer's status line says `press u again: that step, no change`; the second `u` shows it
linear too (`no more to undo: plot step, no change`); `U` and `U` give the two steps again, the
transient linear after each.

- **A kind the user set** (the axis menu, Graph > `Axes...`) comes back with its step, as the
  step holds it.
- **A step taken after that load is never touched**: `u` of an edit made since gives back what
  it took, as before. On one analysis `u` and `U` walk as they did.
- A strip of traces kept on their own data (an earlier run that is still loaded) keeps the kind
  of that data.
- **With NOTHING shown at the load** (the waveforms cleared, then Ctrl-R onto another analysis)
  the steps follow too: `u` brings the strips back on the kind of the result in view. A reload
  of the same analysis rewrites nothing (the viewer notes the analysis of the follow before).

The code: `wviewer::step_follow` (new, pure: one step), `wviewer::stack_follow` (new, pure: a
list of steps), `wviewer::hist_follow` (new: both lists, in every tab), `wviewer::follow_moved`
(it asks it where a load owes the strips the follow, and where nothing was shown).

## Rows

`tests/headless/test_wave_undo_follows_view_2085.tcl` (in both lists of
`tests/run_regression.tcl`): V2085-1 on both arms (the pure rule, both lists, the tabs' records,
the doors), V2085-2 to V2085-5 with a display (the card's steps with a real right-button box
and real keys, the walk of `u` and `U` to both ends against a hand list, a kind the user set,
the same analysis, two tabs and two windows, nothing shown at the load).
Two rows of `test_wave_follow_at_reload_1987` stated the older picture and were turned: FV6 (the
first `u` after a Ctrl-R showed the kind of that edit's time over the other result) and FV14
(`u` after a visit of another analysis showed a range typed on a plain strip again). No row of
`test_wave_axis_undo_and_follow_1971` moved for this issue.

## Limits

- **A run's plot is not such a load**: the steps of before a RUN of another analysis come back
  as they were taken, except the step of the plot itself (the card `u and U across a run`, which
  the user answered to leave; `wviewer::replace_step_kind`). The same after the plot button `~`
  with rows ticked. So at the run door `u` can still put a strip on a window of the analysis
  before: a strip of your own kind made by hand and put first under Shared X, a run of another
  analysis, `u` of the plot's step: both strips on your strip's range, the same before this
  change (a run rewrites no step).
- **A range typed on a strip whose kind nobody set goes from the steps too** when they follow
  another analysis: after a visit of an AC result and the way back, `u` no longer shows a range
  typed over the transient before the visit (it did; row FV14).
- A step that holds traces kept on data which is still loaded at that load, and is dropped
  later, comes back as it was taken.
- The steps of a tab that is not shown follow as the tab's own strips do.
- **A replay of a session's log** (Tools > `Replay action log...`) does not end on the
  session's strips where the session held a Results > `Select…`: the Select writes no line of
  the log, so the replayed Ctrl-R reads whatever is selected then, the steps do not follow, and
  the session's did (older cause; before this change the two agreed on this road by chance).
- **The word of a press that showed nothing** (`press u again: that step, no change`) stands on
  the viewer's line after a tab switch and after a Ctrl-R (older, issue 1971's word is the
  window's); steps that follow show nothing more often, so the word is met more often.
- Two analyses of one X kind (a transient and a DC sweep, AC and noise): no strip follows
  between them, on screen or in a step.

## Open

**Choices of this issue, for the user to confirm:**

1. **The steps follow at the load, not at the press of `u`** (so a step taken since is never
   touched, and a state saved before the user's mark existed keeps its kinds through `u`). The
   alternative: decide at each `u` from the strips on screen; it brings a typed range of a
   plain strip back after a round trip (row FV14 as it was), and takes back less faithfully a
   kind that carries no mark.
2. **`U` follows as `u` does** (the card names `u`).
3. **Across a run** (the first Limit): left as the user answered it before.
