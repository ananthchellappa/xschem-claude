# 2080 — The refresh at the end of a run leaves the schematic window on the tab that was in view

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=1`

Item U of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`run-that-ends-well-takes-the-tab-in-view-away-with-a-gesture-left-in-it`, option `back`;
issue 2011, Limits; older: issue 0684). The receipt is
`doc/claude/left_1915_batch/receipts/R10-U-fix.md`; the probes and logs are in
`/home/analog/gbs15/R10/U/`. This file describes the last state.

## What a user did and saw

While an ASE-L run goes on you work in another tab of the schematic window. When the run
ended well, the schematic window went to the design's tab by itself. A wire or a move begun
in the other tab was left in that tab, which was no longer shown. A run that failed or was
stopped left the other tab in front.

Why: the end of a run that ended well refreshes the annotation on the design's sheet
(`ase::ui::annot_refresh_after_run`, issue 0684). The refresh goes to the design's tab, and a
tab that becomes current is the one the schematic window shows. The way back went to where
the editor was, and at the end of a run that is the Waveforms window (the run plots into it):
a window of its own. So the schematic window stayed on the design's tab.

## What it does now

The refresh notes the tab the schematic window shows before it goes to the design's tab, and
puts that tab back in front before the editor returns to the window it was on
(`ase::ui::annot_front_back`). The design's annotation is refreshed all the same: the numbers
on the design's sheet are the new ones when you go to its tab.

Nothing in the tab in view is given up: a wire being drawn there is still in hand, and the
next click puts it down. The status label reads the line of the tab in view again (issue
2079). The short form of issue 2011 (`The netlist lacks R12: ...`) is owed to the design's
tab and is read when that tab comes in front, as it already was after a run that failed.

Rows: `tests/headless/test_run_end_keeps_tab_in_view_2080.tcl` (V1 to V6, display arm), and
row T1c of `tests/headless/test_netlist_lacks_said_at_run_end_2011.tcl`, which ends a real
run of a session window (it held the earlier behaviour and now holds this one).

## Limits

- The schematic window draws the design's sheet and then the tab in view again: on a slow
  display the design can be seen for an instant at the end of the run.
- The Command window says one line more at the end of such a run: `window 6 activated:
  test_res.sch` for the tab that is put back in front, after `window 3 activated:
  tb_bandgap.sch` for the design's tab (which was said before too).
- With the design's tab busy (a form of a key waiting in it) the refresh cannot leave that
  tab, as before: the engine does not leave a busy tab.
- A design in a window of its own, or already in view, or held by no window: as before.
- A campaign's points and `Re-run Point` do not refresh the design's annotation at their end
  and turn no tab. A change of the result in view (Results > `Select`) refreshes it through
  the same proc and leaves the tab in view too (by reading, not driven).

## Open (the user's to decide)

1. The lines `window <n> activated` at the end of such a run. Built: each tab that comes in
   front says its line, the visit to the design's tab included (as before) and the tab put
   back (new). The alternative: the visit and the way back say nothing.
