# 2230 — The replay door says the error of its file chooser

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-11 fix=taken open=0`

Item RA of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `three-small-things-of-the-replay-door-older`, option `build` ("The door says the
error in the Command window; the filter shows the session logs"). Older than the round; an
open card written at the end of item C of the first batch. The card's second thing (the
filter) is the first thing of issue 2196 and is built and tested there. Receipt:
`doc/claude/left_1915_batch/receipts/R12-RA-fix.md`. Suite:
`tests/headless/test_replay_door_says_chooser_error_2230.tcl`.

## What a designer did and saw

Tools > `Replay action log...` opens a file chooser. When the chooser itself raised an error
the door kept nothing of it: no chooser came, nothing was replayed, and nothing was said
anywhere (`replay_action_log_dialog` ran the chooser inside a `catch` and answered 0).

## What it does now

The door says one sentence where it says its other outcomes, the Command window, in red:

`# replay: the file chooser failed and nothing was replayed (<the error's own words>). To give the file by name, type: replay_action_log_run <file>`

It answers 0 and raises nothing (a menu entry has nowhere to put an error). The cure it
names was followed as written right after the failure: the line typed in the Command window
replays the file. A chooser that is given up (Cancel, its corner) says nothing, as before;
a chooser that answers a file replays it, as before.

## Limits

- Where there is no Command window the sentence has nowhere to go: without a display the
  door answers 0 with no word, as before (there is no chooser there either). Whether the
  door should also write on the terminal is issue 1619's Open 4, the user's.
- With the Command window closed the sentence is in its pane, unseen until the window is
  raised (Alt+F5), as the door's other sentences are (issue 1619, Open 4).
- The error was made by a stand-in in the suite; no real failure of Tk's chooser was met.
