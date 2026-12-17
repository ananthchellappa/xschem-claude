# 1846 — Plot Difference (Alt-Shift-D) plots the first net minus the second

**STAMP:** `v1 claim=fixed tree=fa0ac9044 stamped=2026-12-16 fix=taken open=1 by=crew-pdorder`

A change of behaviour on the user's ruling, built in the private tree
(`~/private/xschem-private`, whose numbers 1790 to 1899 are) and handed to this tree as a
patch on the user's request of 2026-12-16. The feature is issue 1727's;
its spec is `doc/claude/specs/ase_l.md`, "Plot the difference of two nets" (R-PD1 to
R-PD12), and its fence `tests/headless/test_ase_plot_difference_1727.tcl`.

## The ruling (2026-12-16), verbatim

"You know that Alt-Shift-D in schematic (that is linked to ASE-L) is to plot difference of
two voltages? Problem - it's plotting the second one chosen (2nd click) minus the first
chosen - which is counter intuitive. ... I want it to plot difference between first chosen
and second chosen"

It reverses the user's words of 2026-11-23 that issue 1727 was built to ("then, when it had
two, it would plot the difference of 2nd minus 1st"). That quote stays in issue 1727 and in
the spec as the record of the first ruling.

## What changed

- `ase::diff_text` (src/ase.tcl) writes `<fn>(first) - <fn>(second)` for the transient and
  the DC sweep, and for AC the magnitude of the complex difference with the first net's
  parts first (the magnitude is the same either way; the text now reads in the same order).
- `ase::diff_label` writes `v(<first>)-v(<second>)`, `mag(...)` for AC.
- `ase::ui::pd_msg`'s second prompt reads `click second net (first minus second); first net
  <name>; ESC cancels`; the entry notice `ase::ui::pd_entry_notice` says the first minus
  the second is plotted; `ase::ui::pd_finish` says `plotted <first> minus <second> as trace
  '...'` and names its refusals the same way round. The new words have the letters of the
  old ones, so the room the slot needs for them is the room it needed (band GQ).
- The comments of those procs and of `ase::plot_difference_for_current`, the Alt-Shift-D
  block of `src/cadence_style_rc`, the tip-of-the-day question `plot-difference`
  (`src/startup_quiz_bank.tcl`: its answer, its `why` and its proof), the spec's section,
  `waveform_viewer.md`, `cadence_bindkey_plan.md`, the two shipped pages
  (`doc/ase_l_tutorial.html`, `doc/waveform_viewer_guide.html`), FAQ Q100 (a dated note on
  top of the answer, which is left as written) and the comment of `run_regression.tcl` that
  registers the fence.

## The fences

- `test_ase_plot_difference_1727` is the one fence of the order. Every row that says which
  way round a difference is taken now writes first minus second out literally, and none of
  them asks `ase::diff_text` or `ase::diff_label` for it. Row GK6 is the real chord and two
  real clicks, net a then net b, plotting a minus b and not b minus a, on numbers that tell
  the two apart (FX3). The bands that plot a difference only to have one to work on click
  the net they subtract from first, so their labels and numbers read as before.
- `test_wave_overlay_latest_1780`, `test_ase_replace_keeps_1765` and
  `test_wave_expr_reattach_1734` used a difference as a fixture. They now ask the product's
  own label which way round two picks are taken (`pd_picks`, and the 1734 suite's `diff`),
  so the trace each row needs is the trace it had before, and a later change of the order
  touches the 1727 fence alone.

## A replayed action log

The gesture writes no command line to the action log (rows GL1, GL2; R-PD10;
`action_logging_checklist.md` row 79a): what it adds are comment lines, the entry notice,
`first net <name>` for the first click and `plotted <x> minus <y> as trace '<label>'` for the
plot. A replay runs nothing for them. So a log recorded before this change replays exactly
as it did (no difference is plotted by it either way), and its comment lines keep saying what
was plotted that day: for clicks on a then b, `first net a` and `plotted b minus a`. A log
recorded after it says `first net a` and `plotted a minus b`.

## Open

1. The user's own use of the key on a real bench (a look): the suites drive the real chord
   and real clicks on Xvfb, not on the user's screen.
