# 2081 — After the plot of a finished run the editor goes back to the window the pointer is in

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=1`

Item U of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`pointer-resting-in-the-sheet-is-not-followed-after-the-end-of-a-run`, option `back`;
rehearsal of the ninth round's look cards, finding F1 of the third agent). The receipt is
`doc/claude/left_1915_batch/receipts/R10-U-fix.md`; the probes and logs are in
`/home/analog/gbs15/R10/U/`. This file describes the last state.

## What a user did and saw

The bench, Tools > `Launch ASE-L`, Session > `Load State`, Simulation > `Netlist and Run`,
and the pointer left resting in the sheet. The run plots into the Waveforms window, and the
editor is on that window when the run ends. A move of the pointer in the sheet then changed
the schematic window's status line once at most, and it stood still at every further move,
until the pointer was taken out of the sheet and in again. A short form said at the end of
the run (`The netlist lacks R12: ...`) stayed in the line for the same reason.

Why: the editor follows the pointer onto a window when the pointer COMES IN. A pointer that
rested in the sheet never came in, so the moves in the sheet were handled for the Waveforms
window.

## What it does now

After the plot and the refresh of the design's annotation, the end of a run that ended well
looks where the pointer is (`ase::ui::back_to_pointer_win`, scheduled by
`ase::ui::run_finished`). When the editor is on a Waveforms window and the pointer rests on
the sheet of a schematic window, that sheet becomes the editor's current one again, by the
engine's own rule for a key typed in a window (`xschem callback_key_window`). The status line
of the schematic window then follows the next move of the pointer, and a wire that was in
hand in the sheet before the plot is still in hand: the next click puts it down.

Rows: `tests/headless/test_run_end_back_to_pointer_window_2081.tcl` (P1 to P7, display arm;
they need a pointer, so without a display every row is a `skip:`).

## Limits

- Only after the plot of a run that ended well. A run that failed or was stopped plots
  nothing and changes nothing here.
- Only away from a Waveforms window. An editor that is on another schematic window of its own
  when the run ends stays there, as before: with several schematic windows the pointer coming
  into one decides.
- The pointer in no sheet (over the session window, a menu, the Waveforms window, another
  program): nothing is done, as before.
- Not while the editor is busy on the Waveforms window, and not away from a copy under way
  there: the engine's rule for a key typed in a window.
- Any other way the editor is left on a window the pointer is not in (the card's option
  `move`) is not cured.
- A campaign's points and `Re-run Point` do not come here: their end is not the end of
  `Netlist and Run` or `Run` (`ase::ui::run_finished`), they plot nothing by themselves, and
  the editor's window is as it was after them.
- Without a display there is no pointer and nothing is asked.

## Open (the user's to decide)

1. With the pointer resting in the sheet of a second schematic window, the editor goes to
   THAT window after the plot (it is the window the pointer is in; row P7), not to the
   design's. Built: the card's words. The alternative: only ever back to the window the
   editor was on before the plot.
