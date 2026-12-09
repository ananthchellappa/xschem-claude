# 2065 — A result that holds one point is said by the Waveform Viewer: it draws no curve

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=1`

Item P of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`result-of-one-point-is-not-in-view-on-its-strip`, option `say`; met at the second reading of
item V of the ninth round; issue 2024, Limits). Receipt:
`doc/claude/left_1915_batch/receipts/R10-P-fix.md`; probes and logs in `/home/analog/gbs15/R10/P/`.

## What a user did and saw

A result that holds one point (the totals of a noise analysis, `Integrated Noise`, when a file
holds no spectral density curves; a sweep of one point) is put on a strip. The strip shows its
names and no curve, on an X window that is not the point's, and nothing said why: it read as a
plot that failed. Measured on the code before this change (suite `test_wave_one_point_said_2065`
on the Tcl of before): a run's plot over a transient of one point, Ctrl-R on it, and the totals
typed in the viewer's own bar said nothing.

## What it does now

Every load that read such a result says one line:

    wviewer: tbrw_ase.raw (tran) holds one point: no curve is drawn from it (a curve needs two points)

Said by the load every plot and the reload make (`wviewer::attach_raw`) and by a file typed in
the viewer's own bar (`wviewer::rawbar_load`), once per load (`wviewer::one_point`,
`wviewer::one_point_say`). A result of several data sets (a stepped run) is said when each holds
one point (`… holds one point in each of its 3 data sets: …`). Nothing else about the strip
changes: its names, its X window and its Y window are as before. A result of two points or more
says nothing. Where the engine's kind for the data is the operating point's, the line names the
file alone: the totals of a noise analysis are read as an operating point, which they are not
(`wviewer: totals.raw holds one point: no curve is drawn from it (a curve needs two points)`; it
read `totals.raw (op)` in the first writing of this issue).

**Where the line is read.** In the Command window (`xschem CIW`); at 1366x768 it comes to the
front with Alt+F5 (pointer over the main window).

## Limits

- The strip's X window is not moved around the point (the card's other option, not chosen).
- The line is said at every load of such a result (every run's plot, every Ctrl-R).
- Results > `Select…` alone reads nothing into the strips and says nothing.
- An operating point read into the viewer is one point too and is said the same way; ASE-L's own
  plots do not load one (`op results have no sweep`).

## Open (the user's to decide)

1. **Where the line stands**: the Command window (built). The alternative: a word on the strip
   itself; not built, nothing of the strip changes.
