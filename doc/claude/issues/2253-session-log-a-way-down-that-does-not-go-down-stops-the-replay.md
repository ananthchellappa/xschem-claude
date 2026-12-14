# 2253 — Session log: a way down that does not go down stops the replay

**STAMP:** `v1 claim=fixed tree=fb0fa086e stamped=2026-12-13 fix=taken open=3`

Item C of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `session-log-a-way-down-that-does-not-go-down-lets-the-replay-go-on-at-the-wrong-level`
(card O17 of the second batch's open cards), answered `build` under the user's words of
2026-12-10, "just go with your recommendation for all". First written down beside issues
2228 and 2234 (the second reader's road 2). Receipt:
`doc/claude/left_1915_batch/receipts/R14-C-fix.md`.

## What a user did and saw

A way down into a block writes `xschem descend -inst <name>` into the session log, and only
where the session went down. Given again by Tools > `Replay action log...` on a sheet where
the instance of that name is no block (a resistor of that name), or where the block's
schematic is not there, the line answered 0 and the replay went on: the lines meant for the
sheet below were carried out on the sheet above. Measured on the code before, in two
xschem: a session went down into the block `x1` and drew a wire there; its log given to a
fresh xschem on a bench where `x1` is a resistor answered `# replayed action log`, and the
wire was on the bench, which read as modified.

## What it does now

1. **The line stops the replay.** While Tools > `Replay action log...` runs a file (and
   where `replay_action_log <file>` typed by hand asks as the door does), a line `xschem
   descend -inst <name> ...` of that file whose way down answers 0 raises, and the replay
   stops there. The Command window comes forward and says the door's two lines, the first

        # replay STOPPED in {<the log>}: xschem descend -inst R1: the window did not go one level down (it is no block here). No later line was carried out: this xschem is not as the session was.

   The words in the brackets are the way down's own reason IN WORDS (`it is no block here`,
   `the block's schematic is not there`, `the block's symbol was not found`, ...), never
   the program's token. WHAT HAPPENED IS ASKED OF THE LEVEL (the repair pass, the driver's
   rulings of 2026-12-13): the way down answers 0 also after the level has changed (a
   block whose file is not there or cannot be read, at a line that carries no `-fallback`:
   the window stands one level down on an empty sheet of the block's name). There the
   replay stops too, and the sentence says what stands on the screen:

        # replay STOPPED in {<the log>}: xschem descend -inst x1: the window is one level down on an empty sheet (the block's sheet could not be loaded). No later line was carried out: nothing is drawn on a sheet that could not be loaded.

   The sentence names no cure (whether a replay belongs in a fresh xschem is the user's open
   rule 1619). No line after the stopped one is carried out. The same log given to a fresh
   xschem on the bench as the session had it ends as the session ended, one level down with
   the wire (row `W2253-P2`). The same without a display. The command typed by hand, called
   by a proc or a script, and a file given to `source`, answer 0 and do not raise, as
   before (the `descend` branch of the dispatcher, `src/scheduler.c`; `replay_stop_down`,
   `replay_stop_why`, `replay_stop_sentence`, `src/xschem.tcl`).
2. **The session's own typed line that did not go down is a comment.** `xschem descend
   -inst R1` typed in the Command window on a device that is no block answers 0 as before;
   the session log held the typed line live, and that line would now stop the replay of
   the session's own log where the session went on. Where the typed line is that one
   command, the log holds `# declined: xschem descend -inst R1` and the answer's comment
   `#= 0`; given again it stops nowhere (rows `W2253-T1`, `T2`) (`descend_inst_no_go`,
   `src/xschem.tcl`). ONLY where the window stands at the level it stood at before the
   line: a typed way down that answered 0 after the window went one level down (a block
   whose file cannot be read) DID go down, and stays the live line it was (row `W2253-T5`).

**Measured again in the same pass** (the card's second thing): a script's `xschem
apply_properties selected` with two devices selected by `xschem select instance`, after the
first load and after a second load (`xschem clear force`, `xschem load`): each time the call
answers 1 and both devices take the value, on the code before this issue too (issue 2226
made the command read the selection as it stands). It no longer stands; no card (row
`W2253-M1`).

## Limits

- **A typed line of several commands whose way down did not go down stays whole and live**
  (`xschem wire 100 100 200 100 ; xschem descend -inst R1`): given again through the door,
  its wire is drawn and the replay stops at that line, where the session went on (row
  `W2253-T4` pins it). The stop is the safe side; the commands after such a way down in
  the same typed line ran on the same sheet in the session, so a comment for the way down
  alone would lose them (issue 2232's rule for a door given up inside a line). Open 1.
- A log written BEFORE this issue that holds a typed `xschem descend -inst <name>` which
  answered 0 in its session (the line is followed by `#= 0`) now stops a replay at that
  line. Take the line out of the log and give it again.
- **After the stop the instance the line names is selected** (the line selects its
  instance before it goes down), as it was after such a line before this issue: a Delete
  key pressed then deletes that instance (row `W2253-7` reads what is selected).
- Where the way down fails AFTER the window went one level down (a schematic that cannot
  be loaded), the window stands one level down on an empty sheet when the replay stops,
  as it did when the replay went on (rows `W2253-3`, `T6`). **A session whose own way down
  ended so** (it typed the way down into a block whose file cannot be read, and went on
  drawing on the empty sheet) writes the live line, and the replay of its own log stops
  at that line: the replay cannot tell that session from one that went down into the
  block's real sheet. Open 3.
- **Not stopped:** a way down refused because the window is busy with another command
  (the answer 0 with the reason `busy`), and the symbol's way down (`xschem descend_symbol
  -inst <name>`, the key `i`) that answers 0. Neither was driven. Open 2.
- The stop is the door's (issue 2232's Limit holds here too): `source`, a script's
  `replay_action_log`, and a file that a line of another file gives to the door.

## Open (the user's to decide)

1. **A typed line of several commands with a way down that did not go down** (the first
   Limit). `stop` (built: the line stays live and stops the replay of that session's log).
   `comment`: the commands before the way down live, the way down its comment, the
   commands after it in no line (issue 2232's rule). Recommended: `stop`, the loud side.
2. **The symbol's way down and a busy window** (the fifth Limit). `build`: the same stop.
   `leave`. Recommended: `build`, after each is driven.
3. (confirm) The session's own typed way down that did not go down is written as `#
   declined: <the line>`, where the level did not change. Where the level changed and the
   block's sheet could not be loaded the line stays live and its replay stops there (the
   Limit above). The other reading: the replay goes on where the level is one down, whatever
   sheet stands there (then a log whose block is gone draws on an empty sheet).

## Tests

`tests/headless/test_way_down_that_stays_stops_replay_2253.tcl`, registered in both lists.
Rows `W2253-1` to `W2253-7` and `M1` run in the suite's own xschem on every arm (the door is
called by the script; its lines are read through a stand-in for the Command window's
writer). Rows `W2253-P0` to `P2` are two more xschem on every arm: a session with a session
log of its own, and a fresh xschem that is given that log on another bench and on the same
one. Rows `W2253-T1` to `T4` type the line in the Command window of a second xschem on a
display and give each log again in a fresh one; rows `T5`, `T6` are the way down into a
block whose file cannot be read (the level asked, not the answer).
