# 2111 — The Descend form's command says why when the window is busy and its target is a new tab or window

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=1`

Item D of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`descend-forms-command-pressed-while-the-window-is-busy-says-nothing` of the batch's decision
page, answered by the user on 2026-12-09 with `say` ("Say this round's sentence there when
the target is a new tab or window `Close the dialog of the command under way first, or let it
end`."). First written down as open card 3 of
`doc/claude/left_1915_batch/receipts/R10-JOIN-JT.md`. Receipt:
`doc/claude/left_1915_batch/receipts/R11-D-fix.md`; probes and logs in
`/home/analog/gbs15/R11/D/`.

## What a user did and saw

The command of the Descend form, `hi_descend` (`src/xschem.tcl`: the form's own command,
and with `target=new_tab` or `target=new_window` what a key or a script runs), returned at
once when the window was busy with more than one command: nothing was asked or made, and
nothing was said. A press that did nothing gave no reason.

## What it does now

With the target a new tab or a new window (`hi_descend target=new_tab ...`, `hi_descend
target=new_window ...`) the command says the sentence of the doors into a new tab (issue
2110), once: the Command window

    Close the dialog of the command under way first, or let that command end: this window is busy with it, so nothing was opened (Descend)

and the status line of the schematic window

    Close the dialog of the command under way first, or let it end (Descend)

Nothing is asked, opened, written or unselected, and the command answers what it answered
(nothing). A line typed in the Command window goes into the session log as a comment
(`# declined: ...`), so that a replay does not open a tab the session never had.

Where a designer meets it (the second reader's measurement in the user's form, on this code
and on the code before the round): the form of Tools > `Insert text` waits, then
Ctrl-Shift-x. Before: nothing said, nothing asked. Now: the sentence.

The form's other commands are silent there, as before: `hi_descend target=current ...`, and
`hi_descend` with no argument (the command that opens the form): no sentence, no form.

## Limits

- The command stops here only when the window carries two marks or more (two commands, or a
  key of the editor's table and one command). With ONE other command waiting it goes on, and
  the door behind it refuses with the same sentence for a new tab or window (issue 2110).
- A key held down says the sentence at every repeat.
- The sentence names the door `Descend` for a symbol view too: the command returns before
  the view is looked up.

## Open (the user's to decide)

1. With the target `current` and with no argument the command still says nothing when the
   window is busy with two commands (the card asked for the sentence "when the target is a
   new tab or window"). The alternative: a sentence there as well.

## Suite

`tests/headless/test_descend_command_says_why_when_busy_2111.tcl` (both registration lists):
rows D1 and D2 (the sentence), D3 and D4 (silent, as before), D5 (a window that is not busy
opens the tab), F1 (a run's wait and the form of Tools > `Insert text` both wait), and with
`--logdir` L1 (the line typed in the Command window: what the session log holds) and L2 (a
replay of that part of the log opens no tab).
