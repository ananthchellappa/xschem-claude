# 2122 — A run started in the ASE-L window leaves the windows as they are

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=4`

Item G, part 2, of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of
the batch's decision page, answered by the user on 2026-12-09
(`a-run-started-from-the-ase-l-window-brings-the-schematic-window-in-front-of-it`, option
`keep`; found by the rehearsal of the tenth round's look cards). Receipt:
`doc/claude/left_1915_batch/receipts/R11-G2-fix.md`. Suite:
`tests/headless/test_run_from_session_keeps_windows_2122.tcl`.

## What a designer did and saw

Tools > `Launch ASE-L`, Session > `Load State`: the Waveforms window comes up in front and
is then the window the editor counts as its current one. A click on the ASE-L window and
Simulation > `Netlist and Run` (or Simulation > `Campaign…`, `Run Campaign`, or `Re-run
Point` in the Campaign Results window): at the start of the run the schematic window came in
front of the ASE-L window, and the keyboard was on the schematic window's frame, where no
key of the sheet arrives. On a small screen the schematic window then covered the ASE-L
window and its status word; the next key typed was lost. It did not happen when the
schematic window was the current one already.

Why: the netlist of a run is made from the schematic window, so the door first makes that
window the editor's current one (`ase::ui::route_design`, through
`ase::ui::design_window` and `ase::ui::raise_window_entry`). That step also raised the
window, asked the window manager to make it the active one, and put the keyboard on it.

## What it does now

The three doors that start a run (`ase::ui::do_run`: Simulation > `Netlist and Run`, the
strip's `N&>` and the run key; `ase::ui::camp_run`: `Run Campaign`;
`ase::ui::campres_rerun`: `Re-run Point`) ask for that step in a new mode, `stay`: the
schematic window (with tabs: the design's tab) becomes the editor's current one, as before,
and the netlist is made from it; a window that is on the screen is not raised, not made
active, and the keyboard is not moved. The ASE-L window (the Campaign form, the Campaign
Results window) stays in front of the schematic window and keeps the keyboard, at the
start of the run and after its end; the key typed next lands where the press was made.

**That holds while every sheet of the editor stands in ONE window** (tabs, with or without
a Waveforms window up). **When a sheet stands in a window of its own** (separate windows,
a tab taken out by `Detach to window`, the design itself taken out) **the step is taken as
before this issue**: the design's window comes in front with the keyboard
(`ase::ui::route_design` asks `ase::ui::sheets_in_more_than_one_window`, which reads the
editor's own list of its sheets and leaves the Waveforms windows out; it reads no
setting). In the mode `stay` the design's window would be the editor's own BEHIND the
window in front, and Edit > `Delete` in the menu bar of the window in front would delete
on the design's sheet, which nobody is looking at: an edit must never land on a sheet
behind the one in view.

The Simulation Log window and the Waveforms window come forward as before (issue 2121 gives
the keyboard back to where it was).

## Limits

- **A schematic window that is NOT on the screen (minimized, withdrawn) is still put back on
  the screen and given the keyboard** by such a run, as before (issue 0616's rule for a
  window that went missing). Open 2.
- **A design that no window holds is still opened by the run, in front**, as before.
- **A design in a tab that is not the one in view**: the run still brings that tab into view
  at its start (the netlist is made from it) and LEAVES it in view, the tab row's mark with
  it; only the raise of the window and the keyboard are held back. A key typed on the
  sheet next acts on the sheet in view (measured: row T1). A designer who looks at the
  schematic window next finds another tab than he left. Open 4.
- **With a sheet in a window of its own nothing of this issue is met** (separate windows:
  row W1; a tab taken out by `Detach to window`: row W2): the design's window comes in
  front with the keyboard, on its frame (where no key of the sheet arrives until a click),
  as before this issue. Measured at the three doors, and while a campaign's first point
  runs: the window in front is the editor's and its Edit menu acts on the sheet in front.
  The design itself taken out into its own window, with another tab in front in the main
  window, is the same line of code and is not driven. Open 5.
- **The highlight of the convergence aid** takes the same step into the design and still
  brings the schematic window forward, as before: it shows something on the sheet. Netlist >
  `Recreate` and Export for Optimizer did so too until issue 2213; since then they leave the
  windows as a run does (that issue's file).
- **The editor's current window after such a run's start is the schematic window**, as
  before; at the end of a run that plots it goes where issue 2081 puts it.
- **Text typed into the `Temp` entry DURING a run** is still taken (a figure) or dropped (a
  text that is no number) when the plot of the run's end holds the keyboard for a moment
  (issue 2121, Open 5). Since this issue the keyboard stays in the entry when the run is
  started from the session window, so that case is now reached there too; before, the
  start of the run itself took the keyboard out of the entry.
- Which window is in front and which has the keyboard is the window manager's doing:
  measured off screen under openbox only.

## Open

1. A look on the user's own X server: after Simulation > `Netlist and Run` in the ASE-L
   window with the Waveforms window the last one the pointer was in, does the ASE-L window
   stay in front and keep the keyboard?
2. Whether a schematic window that is minimized should stay minimized at such a run (built:
   it is put back on the screen, as before).
3. Whether Netlist > `Recreate` and Export for Optimizer should leave the windows as they
   are too: answered and built as issue 2213 (they do).
4. Whether the three doors should put the editor BACK on the tab (or window) it was on once
   their work ends, so that the tab in view after the door is the one of before it (built:
   the design's tab stays in view). It was built and measured, and taken out again: one
   row of `test_ase_window`, W6m2, checks that a run makes the design the editor's sheet,
   and it reads that after the run has ended; nobody was asked where the editor should
   stand after the run. The cut is kept ready (the receipt of part 2, card Open G14).
5. Whether a designer with separate windows, or with a tab taken out into its own window,
   is content that the design's window comes in front with the keyboard at such a run
   (built), or wants the windows left as they are there too (it needs Open 4's put-back,
   and that does not hold while a campaign runs).
