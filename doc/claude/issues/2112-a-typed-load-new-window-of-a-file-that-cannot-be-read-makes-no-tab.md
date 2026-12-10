# 2112 — A typed `xschem load_new_window` of a file that is there and cannot be read makes no tab

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=2`

Item D of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`typed-load-new-window-of-a-file-that-cannot-be-read-makes-a-tab-with-an-empty-sheet-unsaid`
of the batch's decision page, answered by the user on 2026-12-09 with `say` ("Say the
sentence and make no tab. As the typed load into the window does now."). First written down
as Open 1 of issue 2030. Receipt: `doc/claude/left_1915_batch/receipts/R11-D-fix.md`; probes
and logs in `/home/analog/gbs15/R11/D/`.

## What a user did and saw

In a window that holds a sheet, `xschem load_new_window <file>` typed in the Command window
for a file that is there and cannot be read (no permission to read it, or a folder of its
path that cannot be searched): a tab came up with an empty sheet under the file's name, and
nothing was said. It is the fault issue 2030 closed at the typed load into the window, at
one more typed door.

## What it does now

The line makes no tab and says the sentence of File > `Open`, once, in an alert and in the
Command window:

    Open: the file cannot be read: <file> Nothing was opened. The sheet in the window is as it was. To open it: make the file and the folders of its path readable (their permissions), then open it again.

The sheet in the window, its unsaved edits, its autosave file and the count of tabs are as
they were. The line goes into the session log as a comment (`# declined: ...`). The test is
the one of the typed load (`load_refused_there()`, `src/actions.c`), asked in the
`load_new_window` arm of the dispatcher (`src/scheduler.c`) before any question.

Who is answered what:

- **A person who types the line** (the Command window, the Execute TCL dialog): the sentence,
  no tab.
- **A script** that runs the line, a session started with `--pipe`, and a session with no
  display: answered as before (with a display the tab with the empty sheet is made). The
  typed load into the window draws the same line (issue 2030).
- **A folder under the name**, typed by a person: refused as the typed load refuses it
  (`load_refused_there()`, issue 2030's rule), with `Open: this is a folder, not a sheet:
  ...` in an alert, and no tab. It made a tab with an empty sheet under the folder's name.
  The card names a file that cannot be read; the folder follows from the same test.
- **A new name** (no such file) still starts a new cell in a new tab, typed or not.
- **Typed in an empty untitled window** the line loads into that window, as before, and is
  refused there by the typed load itself, with the same sentence, once.

## Limits

- A typed line that names several files is noted as one that did not run when one of them is
  refused, also when another of them opened: the session log then holds the whole line as a
  comment.
- The reopen flags (`-lastopened`, `-lastclosed`) typed by a person are tested the same way;
  the keys that use them (Ctrl-Shift-o, Ctrl-Shift-t) are not typed lines and are as they
  were. Not driven.
- A file that opens and is no sheet is not tested here, as at the typed load.
- A link that leads nowhere starts a cell under its name, typed or not, as before (the
  second reader's measurement).

## Open (the user's to decide)

1. A script's `xschem load_new_window <file>` of such a file, or of a folder, still makes the
   tab with the empty sheet (the narrower reading: the card says "typed", and the typed load into the
   window leaves a script alone). The alternative: refuse for a script too, with the sentence
   in the Command window and on the error stream.
2. The file chooser's and the Library Manager's door, which run this command for a name the
   user picked, are not typed lines and are as they were. The alternative: the same test
   there (File > `Open` and File > `Open in new window` already refuse a name the file dialog
   gave: issue 1995).

## Suite

`tests/headless/test_typed_load_new_window_unreadable_2112.tcl` (the display arm's list: a
typed line is a person's only with a display; without one the suite says so in a `skip:`
line): rows T1 (not readable), T2 (a folder that cannot be searched), T3 (typed in the
Command window itself), T8 (a folder under the name), T4 to T7 (what must stay), and with `--logdir` L1 (what the session
log holds after the refused line) and L2 (a replay of that part of the log makes no tab).
