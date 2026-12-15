# 2297 — Replay: a line that would open the sheet in front a second time asks `Already open`

**STAMP:** `v1 claim=fixed tree=971122bfe stamped=2026-12-14 fix=taken open=1`

Item C, part 2, of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`: an older fault measured in part 1's last pass (issue 1954's ground), given to this part by the driver; with it the Limit of a door taken at `Already open` (`/home/analog/gbs15/driver/verify14_C2.md`, F3). Receipt: `doc/claude/left_1915_batch/receipts/R14-C-fix.md` (`## Part 2`).

## What a user did and saw

Measured on the tree as it stood (suite `test_replayed_second_view_asks_2297`: 6 rows red).
A log whose line is `xschem load_new_window {<file>}` (also with `-window`) or `xschem load
-gui {<file>}`, given to Tools > `Replay action log...` in an xschem whose window in front
shows <file>: a SECOND view of the sheet was made with no word, and the next line's wire
was drawn in the new view. A hand is asked `Already open` there (issue 1954); a replay was
not.

## What it does now

`already_open_ask()` (`src/xinit.c`) asks a line of a file the replay door is running as it
asks a hand, the rule each road already has where ANOTHER window shows the file. `OK`: the
second view is made and the replay goes on. `Cancel`: the road stops the replay with the
sentence of a line that made no tab. A script that calls the command itself is not asked.

## Limits

- MEASURED AND LEFT: a door the session TOOK at `Already open` (`OK`) asks its box again in
  the middle of a replay of that session's own log (rows `V2`, `V4`, `V6`: one box at `OK`;
  the reader's F3). The box is the safe side: without it a log given to an xschem that
  shows the file for another reason would make a second view with no word.
- 23 suites that replay tab-making lines were run on the display arm after the change: none
  met the box (`/home/analog/gbs15/R14/C/p2/runs/risk_2297_gui.txt`).

## Open (the user's to decide)

1. OPEN. The box at a replay of a session that answered it `OK`. Options: `leave` (as
   built: asked again); `do-not-ask` (the log holds the answer, so a replay of the door's
   own line does not ask; a second view then comes with no word wherever the file is open).

## Tests

`tests/headless/test_replayed_second_view_asks_2297.tcl` (display arm only): rows
`R2297-V1` to `V8`, `Z`.
