# 2213 — ASE-L: Netlist > Recreate and Export for Optimizer leave the windows as a run does

**STAMP:** `v1 claim=fixed tree=e167d3484 stamped=2026-12-12 fix=taken open=2`

Item WA of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card
`a-minimized-schematic-window-and-the-other-ase-l-doors-still-bring-the-schematic-window-in-front`,
option `stay-doors` ("`Recreate`, `Display` and `Export for Optimizer…` leave the windows as a
run does. One word at each door; the highlight stays as it is"; issue 2122, Open 3). Receipt:
`doc/claude/left_1915_batch/receipts/R12-WA-fix.md`. Suite:
`tests/headless/test_ase_netlist_doors_keep_windows_2213.tcl`.

## What a designer did and saw

Session > `Load State` brings the Waveforms window up, and that window is then the one the
editor counts as its current one. A click on the ASE-L window and Simulation > Netlist >
`Recreate`, or Tools > `Export for Optimizer…`: the schematic window came in front of the
ASE-L window and the keyboard went to its frame, where no key of the sheet arrives. A run
started the same way has left the windows alone since issue 2122.

Why: both doors take the step into the design for their netlist (`ase::ui::route_design`),
and asked for it in the mode that raises a window that is on the screen (`ifhidden`).

## What it does now

`ase::ui::do_netlist_recreate` and `ase::ui::optexport` ask for that step in the mode `stay`,
as the doors that start a run do: the schematic window (with tabs: the design's tab) becomes
the editor's current one, the netlist is made from it, and a window that is on the screen is
not raised, not made active, and the keyboard is not moved. The ASE-L window stays in front
and keeps the keyboard; the folder chooser of the export comes up over the ASE-L window, as
before.

**Netlist > `Display` was measured and is not changed.** It reads the netlist that is there
and takes no step into the design: the schematic window was never brought forward by it (the
ASE-L window stays above it; the netlist's own window comes up with the keyboard, and the
editor is left on the window it was on). The card's `Today` named it beside `Recreate`; a row
of the suite (WA2213-S3) holds what it does.

## Limits

- **A schematic window that is NOT on the screen (minimized, withdrawn) is still put back on
  the screen, in front, with the keyboard**, by `Recreate`, by the export and by a run, as
  before (measured at the three doors). That half of the card was not chosen (issue 2122,
  Open 2; issue 1984, Open 2).
- **When a sheet stands in a window of its own** (separate windows, a tab taken out by
  `Detach to window`) the step is taken as before: the design's window comes in front with
  the keyboard. It is the one rule of `ase::ui::route_design` (issue 2122), which a run meets
  too; it was not driven again at these two doors.
- **A design in a tab that is not the one in view** is brought into view by these doors and
  left in view, as a run leaves it (issue 2122, Open 4).
- **The highlight of the convergence aid** still brings the schematic window forward: it
  shows something on the sheet (the card).
- **A design that no window holds** is still opened by these doors, in front.
- Which window is in front and which has the keyboard is the window manager's doing:
  measured off screen under openbox only.
- **The tab in front changes**: with another bench's tab in front in the schematic window,
  `Recreate` and `Export for Optimizer…` put the session's own bench's tab in front there,
  before and after this issue alike, as a run does (issue 2122, Open 4).

## Open

1. A look on the user's own X server, as for issue 2122 (its Open 1).
2. Whether a minimized schematic window should stay minimized at these doors and at a run
   (not built; issue 2122, Open 2).
