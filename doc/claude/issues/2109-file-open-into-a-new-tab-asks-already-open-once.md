# 2109 — File > Open into a new tab asks `Already open` once

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=2`

Item D of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`with-a-place-free-file-open-on-a-sheet-another-tab-shows-asks-already-open-twice` of the
batch's decision page, answered by the user on 2026-12-09 with `once` ("Ask once. The second
box goes; one `OK` opens the tab."). First written down as defect card T8 of
`doc/claude/left_1915_batch/receipts/R10-T-fix.md`. Receipt:
`doc/claude/left_1915_batch/receipts/R11-D-fix.md`; probes and logs in
`/home/analog/gbs15/R11/D/`.

## What a user did and saw

With the setting `open_in_new_window` on (typed `set open_in_new_window 1` in the Command
window), a second tab on another sheet, and File > `Open` of the bench that the first tab
shows: the box `Already open` came, was answered `OK`, and the same box came again; after the
second `OK` the sheet opened in a third tab. The Open command asked (`ask_new_file()`,
`src/actions.c`), and the command it then runs (`xschem load_new_window <file>`,
`src/scheduler.c`) asked again for the same file. Older than this round; nothing was lost,
one `OK` more.

## What it does now

The box is asked once. After `OK` at the Open command's box, the command it runs is told that
the question was answered at this press for this file (`already_open_answered()`,
`src/actions.c`) and does not ask a second time: one `OK` opens the sheet in a new tab.
`Cancel` opens nothing and the tab in front stays, as before. The same holds for Ctrl-o,
which runs the same command.

What was not changed:

- `xschem load_new_window <file>` typed, run by a script or by another door (the file
  chooser, the Library Manager) asks its own box once, as before, also right after a press of
  File > `Open`: the answer is good for one press and one file.
- With `open_in_new_window` off, File > `Open` of a sheet another tab shows asks once and
  loads into the tab in front, as before.
- With every place for a tab taken there is no box: the sentence comes and the tab in front
  stays (a choice kept on the decision page).
- The session log of the press is one line, `xschem load_new_window {<file>}`, as before.

`Cancel` at `Already open` and the session log. The press left the live line `xschem load`
(the wrapper of every menu pick wrote it, because nothing had logged itself), and a replay
of the log then opened the Load form and waited for a hand. Now the door writes the comment
`# declined: xschem load` in its place, the form the tree writes for a door that did nothing
(`door_stop_log()`, `src/actions.c`), at both places where File > `Open` asks `Already
open`: the open, into a new tab or into this window, of a sheet another tab shows; and the
open over the window when another window went down from the sheet (this second place by
reading: no row drives it). A replay of that part of the log opens no form, asks nothing and makes no
tab. The press answered `OK` logs what it logged.

## Limits

- The box's words and its buttons are as they were (issue 1954).
- The setting `new_file_browser` (the file chooser) never asked twice; it is as it was.
- A File > `Open` given up at the Load form (no box at all), and one whose picked name is
  refused because the file cannot be read, still leave the live line `xschem load`, and a
  replay waits at the Load form. Older; not built (Open 1).
- In the full house the Command window shows `xschem load_new_window {<file>}` under the
  refusal's sentence (the second reader's measurement, both trees). Older; not changed.

## Open (the user's to decide)

1. A File > `Open` given up at the Load form leaves the live line `xschem load` in the
   session log, and a replay waits at the Load form. `repair`: the comment `# declined:
   xschem load` there too (one more line in `ask_new_file()`, where the form answers no
   name, and a row; the refusal of a file that cannot be read is the same line's neighbour).
   `leave`: as it is.
2. (confirm) A door given up at `Already open` is a comment in the session log (`# declined:
   xschem load`). The other option: as before the round, the live line.

## Suite

`tests/headless/test_open_asks_already_open_once_2109.tcl` (the display arm's list; without a
display there is no file dialog and no box, and the suite says so in a `skip:` line): rows O1
(one box, the tab made), O2 (`Cancel`), O3 to O5 (what must stay), and with `--logdir` L1
(the session log of the press that opens), L2 (`Cancel` at the File menu's own entry: no
live line, the comment) and L3 (a replay of that part: no Load form, no box, no tab). Row O8a of `tests/headless/test_already_open_question_1954.tcl` said
"asks twice" and now says once.

The join of the eleventh round (items D and Y; `doc/claude/left_1915_batch/receipts/R11-JOIN-JT.md`)
added J1, J2 and J9 (a display): the two doors through the REAL Load form, whose OK button
runs `file_dialog_ok_goes_in` since issue 2157. File > `Open` with the setting on asks
`Already open` once (OK opens the tab, Cancel nothing). File > `Open in new window` asks it
once where the tab in front shows the sheet itself and not where another tab shows it, as
before (issue 1954, its Open point 4, the user's).
