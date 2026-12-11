# 2103 — A way down pressed while a point of a campaign runs says the true reason

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=4`

Item B of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`way-down-refused-while-a-point-runs-says-the-autosave-file-cannot-be-written-when-it-can`
(beside issue 2087; item W's defect card O4 of the tenth round, the reader's finding),
answered `true` by the user on 2026-12-09. The receipt is
`doc/claude/left_1915_batch/receipts/R11-B-fix.md`.

## What a designer did and saw

A campaign of ASE-L has run. The bench is edited, the schematic window is inside a block,
and the bench's autosave file is read-only. `Re-run Point` in Campaign Results: the point's
trip goes up to the bench and cannot come back down beside that file, so the schematic
window is on the bench while the point runs, and its status line reads `Not going down:
File > Save first (autosave file not writable).` The file is made writable while the point
runs, and the way down into the block is pressed.

The card read that this press is refused with the words about the autosave file. Measured
on the code before the change (`/home/analog/gbs15/R11/B/logs/m2_o.log`), the press does
something else with the same effect for the reader: for the time of a point the schematic
window is marked busy, the way down is NOT ENTERED (the command answers 0, `xschem get
descend_error` reads `busy`), and nothing at all is said. What the designer reads is the
status line of the EARLIER refusal, which still stands and names a cause that is no longer
there. In the session log a way down run through the log's wrapper (`menu_action_logged`,
as the command palette runs `Push schematic`) left the live line `xschem descend -fallback`
for the way down that was not made: a replay of the log went down into the block where the
session stayed on the bench.

## What it does now

The refusal stays: the window stays where it is while the point runs. The press now says
the true reason, in the window that the campaign's wait holds busy:

- status line, at every press: `Not going down: a point of a campaign is being run again. Wait for it to end, then go down again.`
- Command window, once for each point: `Descend: not going down. A point of a campaign is being run again in ASE-L, and the schematic window stays where it is until the point has ended: wait for it to end, then go down again. Nothing was changed.`

and while a campaign runs (`Run Campaign`):

- `Not going down: a campaign is running. Wait for it to end, then go down again.`
- `Descend: not going down. A campaign is running in ASE-L, and the schematic window stays where it is until the campaign has ended: wait for it to end, then go down again. Nothing was changed.`

`Descend symbol` begins its sentence with its own name. Said at the dispatcher's `descend`
and `descend_symbol` (Ctrl-x and Ctrl-y in the Cadence-style keys, the OK of the Descend
form that the key `e` and Edit > `Push schematic` open, Edit > `Push symbol`, the command
palette, the typed command) and at the key arms `e` and `i` of the engine (`descend_busy_say()`,
`src/actions.c`; `descend_busy_say`, `descend_busy_words`, `src/xschem.tcl`). The sheet, its
`*`, the autosave file and the selection are as they were. When the point has ended the way
down goes down.

The session log: where the sentence is said, the way down that was not made is one comment
(`# not going down while a point of a campaign runs: xschem descend`) and no live line; a
replay of the log ends on the sheet where the session stayed.

## Limits

- A window that is busy for another reason (a dialog of another command, a wait of its own)
  says nothing at a way down, as before, also while a campaign runs in another window. The
  command palette's entry still leaves its live line in the session log there.
- A single run (`Netlist and Run`) is not a campaign: nothing is said there.
- `Stop` is not named: the sentence says to wait.
- In a narrow window the short form is cut at its end in the status line; the whole
  sentence is in the Command window.
- The short form stands in the status line until another line takes its place, as every
  refusal's does, also after the point has ended; the earlier refusal's line stands until
  the press.
- The Descend form's own command pressed while the window is busy is another card of this
  round (`descend-forms-command-pressed-while-the-window-is-busy-says-nothing`).

## Open (the user's to decide)

1. A way down pressed in a window that is busy for another reason says nothing (Limits,
   first point): one sentence there too, or leave it.
   **Answered `cure` in the twelfth round (2026-12-11): built as issue 2172**; the first
   point of the Limits above no longer holds, and rows U3 and U3b of this issue's suite were
   turned to hold the new sentence. This file's stamp line counts this point until the landing.
   Since issue 2172 the Descend form's raw line `hi_descend: cannot descend into <name>
   (busy)` is no longer said under this issue's sentence on a display (the rule of issue 1956).
2. Name `Stop` (the Campaign form's) in the sentence where it can be pressed, or leave
   "wait for it to end".
3. A held line of the status line stays after its cause is gone, until something else is
   said there: the earlier refusal's line (`autosave file not writable`) after the file can
   be written again; this issue's line after the point has ended; issue 2099's short form
   after the way it names has been done and after the next edit, whose autosave file is
   written. Take such a line down when its cause is gone, or leave it. One class, older.
   (2026-12-11: answered `take-down` and built: issue 2174. This issue's line comes down
   when the campaign, or the point, has ended.)
4. **A look is owed**: driven off screen; the user's own eyes on their own screen have not
   seen it.

## Suite

`tests/headless/test_way_down_while_a_point_runs_2103.tcl` (both arms; the point run again
by the product's own `Re-run Point` needs a display). U1, U2 a point, a campaign; U5 the
key `i`; U6 the Descend form's OK; U3, U3b busy for another reason; U4 not busy; L1, L2 the session log and its replay (a session
started with `--logdir`); P1 to P4 the card's road with a stand-in simulator that holds the
point. The tip-of-the-day question is `way-down-while-a-point-runs`.
