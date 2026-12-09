# 2066 — Every name of the Waveform Viewer's legend is cut by the room it has, in its middle: a signal's name too

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=2`

Item P of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`long-signal-name-is-not-cut-in-the-legend-and-runs-into-its-neighbours`, option `cut`; issue
2020, Limits). Receipt: `doc/claude/left_1915_batch/receipts/R10-P-fix.md`; probes and logs in
`/home/analog/gbs15/R10/P/`.

## What a user did and saw

Since issue 2020 the legend cuts the name of an expression row by its share of the strip. The
name of a row that is one signal was not cut: at a Waveforms window 683 px wide (the width it
opens with at 1366x768) two rows `out_differential_positive` and `out_differential_negative`
beside other waveforms on one strip ran into each other and into their neighbours. Measured on
the code before this change (suite `test_wave_legend_cut_signal_2066` on the Tcl of before): the
strip was told to draw both names whole.

## What it does now

`wviewer::legend_fit` looks at EVERY waveform of a strip: the name the legend shows
(`wviewer::trace_label`), measured in the legend's own font; a name that does not fit its share
is cut in its middle (`wviewer::name_cut`: head, three dots, tail), a signal's as an
expression's. With four names on a strip 683 px wide, in a 13 px text:
`v(out_differential_positive)` and `v(out_differential_negative)` are cut, differ, and fit.

**Two names that the cut would make equal stay whole.** With six names on a strip 683 px wide
the share fits nine characters and the middle cut would give both `out...ive`: no cut within
that room keeps them apart, so both are drawn whole, as every signal's name was before this
issue (they touch their neighbours; two curves never stand under one same name). The same for
four names of two differential pairs (`xamp.xstage1.vout_pos`, `…1.vout_neg`, `…2.vout_pos`,
`…2.vout_neg`): the middle cut makes the two stages equal at every width below the names' own,
and the four stay whole. In a room where the middle cut keeps them apart (the same six names at
1150 px) they are cut. (The first writing of this issue cut such names a second time, from
where they first differ; in sets of more than two names that made other names equal, a
differential pair among them, and it is taken out again.)

The cut is on the strip only. The model keeps the whole name: a saved state, the session's rows
and the viewer's records hold it, and a wider window draws it whole again (measured: 1900 px).
A digital strip (names beside the lanes) is left alone. The ending of a waveform kept on an
earlier result (`@14:02`, a saved result's name) is not cut; the name before it is.

## Limits

- **A state, a sheet with strips or a results file written before this change draws with cut
  names** where a signal's name does not fit: a visible change, the one the card asks for. The
  stored names are as they were.
- A cut name is never shorter than nine characters, also where its share is (issue 2020's rule):
  with very many names on a narrow strip the names still touch.
- Names that differ only in their MIDDLE read the same after a middle cut and therefore stay
  whole, at every width below their own; names that are the same whole stay cut (two waveforms
  of one signal).
- A name that stays whole touches its neighbours, as before this issue.
- Without a display nothing is measured and nothing is cut.
- The mark in bars of issue 2019 at a name's end (`wviewer::name_cut`) is met only in a state of
  before issue 2043; untouched.

## Open (the user's to decide)

1. **What the legend does when the middle cut makes two names equal** is not on the card.
   Built: they stay whole. The alternatives: both cut alike (`out...ive` twice), or a second cut
   from where the names first differ (`out...pos`, `out...neg`), which needs a rule for three and
   more names.
2. **A room narrower than three letters** used to leave an expression's name whole (the count of
   letters came out below one); it is now cut to nine characters like every other.
