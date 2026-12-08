# 1967 — The supply sentence of a co-simulation goes up for a campaign's points and for `Re-run Point` too

**STAMP:** `v1 claim=fixed tree=ec5d5d852 stamped=2026-12-07 fix=taken open=3`

One card of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the user on
the evening of 2026-12-07 (`supply-sentence-silent-for-campaign-points`, option `say`) and built in
its seventh round (item Q). It continues issue 1949. Receipt:
`doc/claude/left_1915_batch/receipts/R7-Q-fix.md`. Suite:
`tests/headless/test_ase_campaign_supply_line_1967.tcl` (registered, both arms).

## What a designer did and saw

A co-simulation bench whose design variable VDD holds `3.3V`. A fresh ASE-L window, Simulation >
`Campaign…`, `Run Campaign` as the first thing the window runs: every point's deck gave the default
bridge models 1.8 V, the campaign ended `Status: Ready` on green, and no line stood over the
status bar. `Re-run Point` after `3.3V` was typed back: the same. Only Simulation > `Netlist and
Run` and `Run` put the line up (issue 1949).

## What it does now

A point of a campaign, and a point run again, is a run of the session window the campaign belongs
to. When the point's deck has been written and its simulator has started
(`ase::campaign_step`), what that deck said becomes the window's record
(`ase::campaign_supply_told`, through `ase::cosim_supply_take`) and the window's notices are
asked again (`ase::ui::nocards_show`, the one rule of the status bar). The line reads, as the
product prints it:

`ASE: the design variable VDD holds '3.3V', which cannot be read as a plain number, so the default bridge models of the co-simulation use 1.8 V. Give VDD a plain number such as 3.3 (Variables > Edit…).`

- It goes up while the first point runs, under `Status: Running`.
- It stands when the campaign has ended, with the run's own status word (`Status: Ready`, or
  `Error` when a point failed).
- It ends as the line of issue 1949 ends: at the window's next run (a plain run, a campaign's
  next point, a point run again: each deck says it again, or not), at a Load State in the window,
  at any change of the supply's text in the window. The same text typed back does not bring it
  back; the next deck does.
- A bench whose VDD is a plain number says nothing, on any road.
- A CAMPAIGN WHOSE AXIS IS THE SUPPLY (an axis over the design variable VDD with `3.3V` and
  `2.5V`): the line is about the deck of the point that runs, and at the end of the campaign's
  last point. It names that point's own text and says where it is typed:

  `ASE: the design variable VDD holds '2.5V', which cannot be read as a plain number, so the default bridge models of the co-simulation use 1.8 V. For this point the text is the value of a campaign axis: write plain numbers in the axis (Simulation > Campaign…, Edit…).`

  (The cure of a text typed in Variables > Edit… is not said for such a point: it does nothing
  for it.)

  It goes when a point's deck no longer uses the default bridges at 1.8 V (the axis given plain
  numbers), and, as ever, when the supply's text is changed in the window. (The first cut took
  the line down at the second point and the campaign ended with no line.)

## Limits

- The Command window still says each sentence once in a session of xschem.
- A campaign started by a script is the session's that holds its state; a script's campaign of a
  state no session holds tells no window.
- Without a display nothing is drawn; the record is kept the same way (rows SP).

## Open (the user's to decide)

1. The Campaign form's note does not repeat the sentence (the form would gain two lines on a
   small screen; the session window's line is the one place). The other choice: in the note too,
   as the notice about OP cards is since issue 1947.
2. The Command window's once-in-a-session rule was left: a second window's campaign puts its line
   up and the Command window stays silent.
3. A script's campaign of the state a session holds puts that session window's line up.
