# 2083 — Waveform Viewer: the X range typed on the user's own strip was gone after a visit of other results and a new run

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=2`

Item V of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`typed-x-range-of-your-own-strip-is-gone-after-other-results-and-a-new-run`, option `keep`: "A
range you typed on your own strip is kept at a run of the analysis it was typed over. The strip
comes back on `X -9 .. -8`, as an empty strip of yours does today; over another analysis it
shows nothing until the range is changed, as now."; the rehearsal of the ninth round's look
cards, finding F4). Receipt: `doc/claude/left_1915_batch/receipts/R10-V-fix.md`.

## What a user did and saw

Over a transient: Graph > `Add Graph`, a trace on the new strip, `Log X` from that strip's axis
menu (the user's own kind) and `1n`, `10n` typed in Graph > `Axes...`: the strip reads
`X -9 .. -8`. It keeps that range, with no curve in it, while other results are in view. Then
Simulation > `Netlist and Run`: the transient again. The strip showed the whole run on its
logarithmic X; the typed range was gone, and nothing said so. An EMPTY strip of the user's kept
its range on the same road.

**Why.** ASE-L's plot of a run under Replace reads the windows the strips store before it takes
its rows out, and hands each strip its stored view back once the rows are in, but only over the
same analysis; a strip that takes none back has its stored X blanked, so that it joins its
subwindow's window (`wviewer::sw_stored_apply`, issue 1736). The result in view before the run
was of another analysis, so the user's strip, which holds its own traces and was never emptied,
had the range it stores blanked with the rest.

## What it does now

**A run's plot does not blank the X window of a strip whose X kind the user set and that the
plot does not fill** (a strip made by hand, or an empty one). The strip keeps the range typed on
it, as the follow at a load leaves it (`wviewer::strips_follow`): after the run of the transient
it reads `X -9 .. -8` again, and Graph > `Axes...` shows the range.

- **At a run of ANOTHER analysis** the user's strip keeps the range too and shows nothing until
  the range is changed, as at Ctrl-R (it showed the whole sweep before, and the range was gone
  for the run that followed).
- **A strip whose kind nobody set** is as before: its typed X is dropped when it follows another
  analysis and does not come back (the card the user left in the ninth round).
- **The strip the run's plot FILLS** (ASE-L's own strip, when the user chose its kind and typed
  a range on it) is treated as before this change: a run of another analysis blanks the range,
  so the plot's own curves show, and the plain strip beside it takes no window from it
  (`wviewer::strips_follow` takes none from a strip whose kind the user set).
- The user's strip still hands its window to no strip a plot makes (issue 2027).

The code: `wviewer::sw_stored_apply` (one condition) and `wviewer::strips_follow` (one
condition).

## Rows

`tests/headless/test_wave_typed_x_kept_2083.tcl` (in both lists of `tests/run_regression.tcl`):
V2083-1 on both arms (the pure rules), V2083-2 to V2083-5 with a display (the card's steps, a run
of another analysis in between, an empty strip of the user's, a strip nobody set, and the
user's kind on the run's own strip in both directions). One row of another suite stated the old
picture and stays turned: MS8 of `test_wave_made_strip_x_2027` (its user's strip is one made by
hand).

## Limits

- **The range is kept whichever analysis the run brings**: the strip stores no word of the
  analysis its range was typed over. Over another analysis it shows nothing until the range is
  changed (Graph > `Axes...`, or `f`).
- A range the user's strip got from a zoom is kept the same way; the strip's kind is what
  decides, not how the window was made.
- When the user's strip shows nothing after a run, the Command window says one line, as
  printed: `v(out) has no data in the window shown, press f in the viewer to fit.` (issue 1780's
  line; the waveforms themselves say nothing).
- **The run's own strip** with the user's kind and range: at a run of another analysis the
  range is given up, and the next plot of the first analysis gives the strip the plot's own
  kind again, as before this change. With ONE strip in the subwindow that strip keeps its
  window at such a run and is empty (older, the same before this change).
- Two analyses of one X kind (a transient and a DC sweep, AC and noise): no strip follows at a
  load from one onto the other, so a range typed on a strip nobody set stays over the other
  result and can show nothing (older).

## Open

**Choices of this issue, for the user to confirm:**

1. **Kept at every run, not only at a run of the analysis the range was typed over** (the first
   Limit; row MS8 moved with it). The alternative, larger: the strip notes the analysis at the
   moment the range is typed, a run of another analysis drops the range as before and says so.
2. **A zoomed window on the user's strip is kept as a typed one is** (the second Limit).
