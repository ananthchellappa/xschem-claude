# 2124 — The run key says the sentence of the state it is pressed in

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=3`

Item G, part 2, of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of
the batch's decision page, answered by the user on 2026-12-09
(`run-key-says-nothing-while-the-editor-is-busy-under-a-campaign-or-re-run-point`, option
`say`; issue 2068, Limits and Open 2). Receipt:
`doc/claude/left_1915_batch/receipts/R11-G2-fix.md`. Suite:
`tests/headless/test_run_key_answers_busy_2124.tcl`.

## What a designer did and saw

The run key on the sheet (Ctrl+Alt+Shift+R), pressed while the editor was busy, while a
campaign was under way or while a point was being run again, said nothing and brought
nothing forward. The menu entry Tools > `Netlist and Run (ASE-L)` said why in each of those
states; the key, the door used most, read as a dead key.

Why: the key is a row of the key table that is passed over while the editor is busy
(`handle_key_press`, `src/callback.c`: an idle-only row), and a campaign and `Re-run Point`
keep the editor busy until their last point.

## What it does now

The key table lets this one action through on a busy editor (`key_chord_answers_busy`). The
key's command starts nothing inside the key press: it notes the press
(`ase::ui::run_for_current`) and the work is done when the press has returned
(`ase::ui::run_for_window`), where each state is answered with the sentence the menu entry
says there, the Command window comes in front the way issue 2068 built (the keyboard stays
on the sheet), and nothing is started:

- the editor busy: `ase: the editor is busy; Netlist and Run was not started. Press the key again.`
- a campaign under way: `ase: a campaign of this session is running, so Netlist and Run
  starts nothing now: wait for it to end, or press Stop in Simulation > Campaign…, then
  press Netlist and Run again` (also `Status: Error` and the line over the status bar of the
  session window, as for the menu entry)
- a point being run again: `ase: a point of this session's campaign is being run again, so
  Netlist and Run starts nothing now: wait for it to end, or press Stop in Simulation >
  Campaign…, then press Netlist and Run again`

A key that is held down repeats: a press that comes less than a second after the last press
on a busy editor says nothing more, so a held key says its sentence once.

## Limits

- **Two separate presses within one second on a busy editor say one sentence.** The second
  is taken for the same key still held.
- **Only this action is let through.** Every other key of an idle-only row is passed over on
  a busy editor, as before. The row itself is still idle-only in `xschem bindings`; the
  answer follows the action, so a key set that moves the chord keeps it. The gate asks the
  ONE row the dispatch will take for the pointer's place (`key_chord_answers_busy()`): a
  chord that carries the run action for a pointer over a graph and another action on the
  sheet is still passed over on a busy sheet (row B4). The pointer's place is asked only
  for a chord that has some row with the run action (`key_chord_carries_run()`); for every
  other chord a busy editor passes the key over before that question, which has side
  effects (the canvas cursor, a graph pan, a marker drag), is asked (row B5).
- **While a box that asks something holds the pointer and the keys** the key does not reach
  the sheet at all, as before.
- **A key held down while the editor is NOT busy** (a run under way) says the run's sentence
  once per repeat, as before this issue: Open 2.
- **During a campaign the Campaign form may come back in front of the Command window**
  right after the key's sentence (issue 1946 puts the form back above the windows a
  refusal raised, so that its `Stop` can be pressed). Off screen at 1366x768, where the
  form covers the Command window, two presses gave two results: the Command window in
  front of all, and the Campaign form in front with the Command window not above the
  schematic window. The sentence stood over the ASE-L window's status bar and was the
  Command window's last line both times. The same code answers the menu entry. Open 3.
- What makes the editor busy, and for how long, is not this issue's (issue 2078).
- The Command window comes forward as for issue 2068: its Limits hold here (a Command
  window the user minimized or closed opens again; measured under openbox only).

## Open

1. A look on the user's own X server: the key pressed during a campaign brings the Command
   window in front with the campaign's sentence, and the keyboard stays on the sheet.
2. Whether the key held down during a run (the editor not busy) should say the run's
   sentence once too (built: as before, once per repeat of the key).
3. Which window should be in front after a refusal said during a campaign: the Command
   window with the sentence, or the Campaign form with its `Stop` (today it differs from
   press to press where the two overlap; older than this issue, issues 1946 and 2068).
