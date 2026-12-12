# 2229 — `replay_action_log <file>` typed by hand asks at a quit line as the door does

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-11 fix=taken open=4`

Item RA of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `replay-action-log-file-typed-in-the-command-window-and-source-still-end-xschem-at-a-quit-line-with-no-question`,
option `build` ("The older typed command asks as the door does"); issue 2169, Open 1.
Receipt: `doc/claude/left_1915_batch/receipts/R12-RA-fix.md`. Suite:
`tests/headless/test_typed_replay_asks_at_quit_line_2229.tcl`.

## What a designer did and saw

A session's log ends with its quit line (`xschem exit closewindow force`, or a typed
`exit`). Since issue 2169 the door asks at that line: Tools > `Replay action log...`, and
`replay_action_log_run <file>` typed or called. The older command, `replay_action_log
<file>` typed in the Command window (the way before the door existed), still ended xschem at
the quit line at once, with no question, over the unsaved edits of the session.

## What it does now

`replay_action_log <file>` typed as a line of the Command window asks at a quit line of its
file as the door does: every question of File > `Quit Xschem`, once.

- Nothing unsaved: xschem ends, as before.
- An unsaved edit: the box `Ask Save`. `Yes` saves and ends xschem, `No` drops the edit and
  ends xschem, as at File > `Quit Xschem`.
- `Cancel`: the replay stops at that line, the lines after it are not run, the sheet, its
  edit and its autosave file are as they were, and the Command window says the door's
  sentence, in red:

  `# replay stopped at the quit line of {<file>}: Quit was not carried out, xschem stays open; the lines before it have been applied`

  The typed command answers nothing and does not raise, so the typed line is written into
  the session's log as a live line, as the door's line is (the lines before the quit line
  have been applied; a `# failed:` comment would lose them at a replay of that log).
- That log given again: the line `replay_action_log <file>`, met as a line of a file the
  door is running, asks too (it would have ended xschem unasked inside the door's replay).
- Typed, it also says the door's one sentence about requests refused for a run under way
  (issue 2195, row S8 of its suite), with the door's own two calls.

"Typed by hand" is the mark the Command window puts on what it evaluates (issue 1930), with
no other file being read, and the command called by the typed line itself. (`replay_action_log_asks`, `replay_action_log`; the door's own
`replay_quit_arm`, `replay_quit_line`, `replay_quit_disarm` do the asking.)

## A replayed `xschem exit force` over work unsaved before the replay (ruling RA-7, the last pass)

`xschem exit force` closes the tab in front, or clears the one sheet, with no question. As
a line of a replayed file it did so in an xschem whose sheet in front held unsaved work of
its own: the work and its autosave copy were gone with no word (the second reader of item
R, rows `X1force`, `X2force`). Now, where a replay asks (the door, and this issue's typed
command), the windows and tabs that hold unsaved work are noted when the replay begins
(`replay_quit_arm`, `replay_unsaved_windows`). A line `xschem exit force` of the file,
met with one of those windows in front and still unsaved, is not carried out
(`replay_quit_line_force`, called by the `exit` branch of `scheduler()`): one red sentence
in the Command window names the file, the line's number and the reason, and the replay
stops there with all kept, as at a quit line answered Cancel. A sheet that was saved when
the replay began is taken as before, whatever the replay did to it since: no box, no
sentence. So is a tab the replay opened, a tab in front that holds nothing unsaved, a
script (`source`, `--script`), the older command called by a script, and a replay without
a display. Rows X1 to X10 of `test_typed_replay_asks_at_quit_line_2229`.

## Limits

- Ruling RA-7 knows a window by its path. A tab that was unsaved when the replay began,
  then saved or loaded anew by a line of the replay and edited again by it, is still
  refused at `xschem exit force` (the safe side); a tab the replay closed and opened again
  under the same path is treated as the one that was there. A replayed `xschem load
  {file}` over unsaved work, and whether the door itself should ask before it begins, are
  not in this ruling (beside `rule 1619`, the user's).
- **`source <file>` is not built**: a log given to `source`, typed or in a script, ends
  xschem at its quit line as the line says (the card's chosen option names the older typed
  command only).
- **A script's road ends as written**: `replay_action_log` called by a script, a suite, or a
  proc that the typed line calls is not asked, as before.
- Without a display nothing is asked (there is no Command window to type in, and no box can
  come up): the quit line runs as written, as the first batch left it (issue 2169).
- **The Execute TCL dialog is not built**: a line typed there ends xschem as written (the
  card names the Command window; Open 3).
- A line typed at the prompt of the terminal xschem was started from carries no mark: it
  ends xschem as written.
- A file whose line fails still raises, as before: the Command window shows the failing
  line's own error and the typed line is a `# failed:` comment of the log.
- A line typed in the Command window that reaches this command through a proc of the
  designer's own is a script's road: not asked, as before (Open 4).

## Open (the user's to decide)

1. CONFIRM. After `Cancel` the typed command does not raise and its line stays live in the
   session's log, as the door's does. The alternative: it raises (the Command window's red
   line alone), and the log holds `# failed: replay_action_log <file>`; a replay of that
   log then does not do what the file's lines before the quit line did.
2. CONFIRM. The line `replay_action_log <file>` met in a file that the door is running asks
   too. The alternative: only the hand's typed line asks, and a session log that holds such
   a line, given again through the door, ends xschem at the inner file's quit line unasked.
3. OPEN. `replay_action_log <file>` (and `replay_action_log_run <file>`, which asks there
   already as the door's own command) typed in the Execute TCL dialog: the older command
   ends xschem at the quit line with no question. Options: `ask` (as in the Command
   window; the door's sentence would still go to the Command window), `leave`.
4. OPEN, low. A line typed in the Command window that reaches `replay_action_log` through
   the designer's own proc (`myreplay <file>`) is ended at the quit line unasked, as a
   script is. Options: `ask` (any typed line under which the command runs), `leave`.
