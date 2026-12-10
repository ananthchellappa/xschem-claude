# 2123 — The Command window names the Waveforms window as its title does

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=0`

Item G, part 2, of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of
the batch's decision page, answered by the user on 2026-12-09
(`the-command-window-names-the-waveforms-window-untitled-sch`, option `name-it`; item U of
the tenth round, defect card O2). Receipt:
`doc/claude/left_1915_batch/receipts/R11-G2-fix.md`. Suite:
`tests/headless/test_ciw_names_waveforms_window_2123.tcl`.

## What a designer did and saw

After Simulation > `Netlist and Run`, when the status read `Status: Ready`, the last lines of
the Command window held `window 5 activated: untitled.sch`. That window is the Waveforms
window; its own title is right. The line read like a sheet nobody had made.

Why: the Waveforms window is an editor window that holds a sheet of no name. The line is
written by `notify_window_active` (`src/ciw.tcl`) each time another window becomes the
active one, and for an editor window it filled the name in from the sheet.

## What it does now

For a window that is a Waveforms window the line says the window's title, for example
`window 5 activated: Waveforms bench (ngspice_state1)`. The name is asked of the viewer's own
record of its windows (`wviewer::token_for_canvas`, `wviewer::title_for`), in the one proc
every activation passes, so it holds at every door: the plot of a run, a click on the
window, Alt+Tab. The window's FIRST line, said while the window is being made (Session >
`Load State` with a saved Waveforms window, the first plot of a session, Tools > `Waveform
Viewer`), is said before the window is in that record: for the length of the statement that
makes the window, `wviewer::open` names the session it is made for
(`::wviewer::making`), and the line asks there. A window that holds a sheet is named by the
sheet, as before.

## Limits

- The line is said when the window becomes the active one, as before; a window that is
  active already says no second line.
- The Waveforms window's sheet is still a sheet of no name inside the editor; only the
  Command window's line changed.
- The schematic window's own first line of a session, said before its sheet is loaded,
  still reads `window 3 activated: untitled.sch` (it is the schematic window, and it has no
  sheet yet at that moment): not this issue's.
- The title is the window's as it stands: for a state that was never saved it reads
  `Waveforms tb_bandgap ((unsaved))`, as the title bar does.

## Open

Nothing.
