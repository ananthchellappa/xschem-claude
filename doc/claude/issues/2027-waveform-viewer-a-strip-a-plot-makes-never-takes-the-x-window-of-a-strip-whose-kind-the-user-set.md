# 2027 — Waveform Viewer: the net of a Direct Plot landed in an empty new strip when the strip whose Log X the user set carried a typed X range

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=2`

Item V of the ninth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`direct-plot-net-lands-in-an-empty-strip-under-a-typed-x`, option `repair`: "A strip that a
plot makes never takes the X window of a strip whose kind you set"; first written down in issue
1987, Open 8). Receipt: `doc/claude/left_1915_batch/receipts/R9-V-fix.md`.

## What a user did and saw

On the bench `test_ac`, over a transient plot with two strips added by hand: the axis menu's
`Log X` on one of them (the user's own kind) and X typed `1n .. 10n` on it in Graph >
`Axes...`. Then Results > `Select…` of a saved AC result, and Results > `Direct Plot` of the net
`minus`. The strips that were there took the AC result's logarithmic X and showed the sweep;
the strip the plot made read `X -9 .. -8`, `Y 0 .. 0.01`: the net just asked for showed nothing,
and nothing said why.

**Why, and where it is decided.** A strip that shares no trace with any strip on screen (a new
strip, a strip getting its first trace) joins the X window its subwindow shows
(`wviewer::view_align`, the user's report of 2026-11-16: a net plotted into a zoomed window
comes up at that zoom). It takes the window of the nearest strip of its subwindow whose X is
known and is the same thing: the same data, the same X column, the same scale. After the read
of the AC result the plain strips show the whole sweep, an automatic X, so they give no window;
the one strip that stores one is the user's own, which the follow at a load leaves alone
(`wviewer::strips_follow`), with the range typed in seconds over the transient. The new strip is
logarithmic like it, so the two had "the same X", and the new strip took `-9 .. -8` on a
frequency axis.

It is one place and it is confined: every door that makes or fills a strip goes through
`wviewer::view_keep` (a trace added: Direct Plot, Plot Difference, the Add Trace dialog, a trace
on a strip added by hand) or `wviewer::view_keep_subwin` (a run's plot), and both end in
`wviewer::view_align`. Shared X Axis (the option of the Graph menu) is another rule and is not
touched (Limits).

## What it does now

**A strip whose X kind the user set gives its X window to no strip a plot makes.** The new
strip joins the window of a plain strip of its subwindow when one stores or shows one; with
none it shows the whole range of the data. In the card's steps the strip of the net `minus`
reads `X 0 .. 12` on a logarithmic X with the curve in it, beside the strips that were there.

- **Both directions**: an AC plot, a strip set to `Linear X` with X typed `1k .. 1Meg`, a
  transient brought by Ctrl-R, a trace on a new strip: it shows the whole transient.
- **The user's own strip is as it was**: its kind, its typed range (it shows nothing over the
  other analysis until the range is changed: issue 1987, Limits), and it still joins its
  subwindow's window when it is itself the strip being filled.
- **Where nobody set a kind, nothing changed**: a new strip still comes up at the window typed
  or zoomed on a plain strip (row MS9), and a Direct Plot of the same analysis into a zoomed
  window still joins the zoom (driven in the user's form: line for line the record of the
  eighth round).
- **`u`** of that Direct Plot takes out the net and nothing more, as before.
- **At `u` of a run's plot** the same holds: a strip that comes back with other traces takes
  the axis of the analysis in view and the X window of a plain strip of that kind on screen,
  never the window of a strip whose kind the user set (`wviewer::replace_step_kind`; it took
  the window of the first strip of that kind in the subwindow, the user's own when that one
  came first).

The code: `wviewer::xkind_user_strips` (new: the strips that carry the user's mark),
`wviewer::view_align` and `wviewer::view_within_x` (one more optional argument, the strips that
give no window), `wviewer::view_keep` and `wviewer::view_keep_subwin` (they name those strips),
`wviewer::replace_step_kind` (the `u` of a run's plot).

## Rows

`tests/headless/test_wave_made_strip_x_2027.tcl` (in both lists of `tests/run_regression.tcl`).
MS1 to MS3 run on both arms, on the pure rules (the `u` of a run's plot among them). MS4 to MS9
need a display: the card's steps at
a Direct Plot with each net on a strip of its own and its `u`, a Plot Difference, a trace on a
strip added by hand, the other direction, a run's plot into the subwindow of the user's strip,
and the window typed on a plain strip, which a new strip still joins. One row of another suite
states the argument list of `wviewer::view_within_x` and was brought along (RK29 of
`test_ase_replace_keeps_1765`).

## Limits

- **The user's strip gives no window also when its range was typed or zoomed over the result in
  view.** A strip stores no word of which analysis its window was set over, so the rule cannot
  tell a stale range from a fresh one. It needs the mark of a kind the user set, which stands
  where the user chose another kind than the plot's own (or chose one on an empty strip). A
  zoom with the mouse moves every strip of a subwindow together, so a plain strip beside it
  gives the window; a new strip shows the whole range only when the user's strip is the one
  strip of its subwindow that stores a window (Open 1).
- **Shared X Axis on** (Graph menu): every strip of a subwindow takes the X range of the first
  strip of that subwindow, the user's own strip too when it is the first. That is what the
  option says, and it is not changed.
- **A net that lands IN the user's own strip** (single-plot mode with that strip as the target)
  is drawn over the range that strip stores, as before; the Command window names a picked net
  whose strip shows a window the result does not reach (issue 1780).
- **The states beside the card** were driven on the suite's fixture, on the code before and
  after: only two differ. A new strip beside a plain strip that stores a window typed over the
  AC result and the user's strip with its stale range now joins the plain strip's window (it
  took the user's); and a new strip beside the user's strip alone, its range typed over the
  result in view, now shows the whole sweep (it joined that range: the first Limit above).
  Shared X Axis on with the user's strip first or last, a net landing in the user's own strip
  (the Command window says `v(a) has no data in the window shown, press f in the viewer to
  fit.`), a second subwindow, and `u` after a run's plot in the subwindow of the user's strip
  read the same before and after.

## Open

**Choices of this issue, for the user to confirm:**

1. **Never, as the card says**, also for a range typed over the result in view (Limits). Two
   facts measured by the second reader go with it. With the strip's Log X set while a transient
   was in view, an AC result brought by Ctrl-R, and X typed `1k .. 100k` on that strip, a new
   strip came up at `3 .. 5` before and shows `0 .. 6` now. (a) The mark that decides this
   cannot be seen: the axis menu ticks `Log X` on that strip as on its neighbours, and a
   neighbour with the same typed range still hands it on. (b) Choosing `Log X` again on that
   strip does not take the mark off. The alternative, narrower: the viewer notes, when the
   strips follow, that the window of a strip it left alone is of the analysis before, and only
   such a window is withheld.
2. **Shared X Axis** (Limits): left. The alternative: under Shared X a strip of another kind
   than the first strip's is not given the first strip's window when the user set that kind.
