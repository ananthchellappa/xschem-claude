# 2243 — A drag of an object that was not selected: the move's line carries the word `deselect`, and the session log ends with the selection the session had

**STAMP:** `v1 claim=fixed tree=285294a47 stamped=2026-12-12 fix=taken open=1`

Item RD of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`
(finding F6 of the second reading of item RB and the card Open RB-7 of its receipt; an older
fault). Receipt: `doc/claude/left_1915_batch/receipts/R12-RD-fix.md`. Suite:
`tests/headless/test_log_ends_as_session_2241.tcl` (rows D and X with `--logdir`; rows O5 to
O7 on every arm). The form of the line is the repair pass's (ruling 1 of the second reading:
`## Repair pass` of the receipt): the first cut wrote a line `xschem unselect_all` after the
move's, which no build writes any more.

## What a user did and saw

With the Cadence keys a drag of an object that was not selected moves it and leaves the
selection as it was before the press. R1 selected, V1 dragged 100 to the left, the Delete key:
R1 is deleted. The session log held

    xschem select_at 200 0
    xschem select_at 0 0
    xschem move_objects -100 0 kissing stretch
    xschem delete

The second line is the press (it selects V1 for the drag, in place of R1) and nothing said
that R1 was selected again after the move: Tools > `Replay action log...` on those lines
deleted V1. With nothing selected before the drag the session ended with nothing selected and
the replay with V1 selected.

## What it does now

The move's own line says that the drag ended with the selection its press had found, with one
word, `deselect` (`end_move_copy_logged()`, `src/callback.c`); after it stands one `xschem
select <kind> <number>` for each object the drag gave back (`log_selection_given_back()`).
No line `xschem unselect_all` is written for a drag.

    xschem select_at 200 0
    xschem select_at 0 0
    xschem move_objects -100 0 kissing stretch deselect
    xschem select instance 7
    xschem delete

The replay deletes R1 and keeps V1 (row D2). With nothing selected before the drag, the
commonest drag, the two lines that were written before are all there is, the second with the
word: `xschem select_at 0 0`, `xschem move_objects -100 0 kissing stretch deselect` (rows D1,
X4). A device, a wire, a text and a shape selected before are each given back (rows D3, D4);
the other profile with the intuitive interface writes the same (row D7).

**The word in the command** (`xschem_cmds_m()` and `xschem_cmds_c()`, `src/scheduler.c`):
`xschem move_objects <dx> <dy> ... deselect` and `xschem copy_objects <dx> <dy> ... deselect`
carry the move or the copy out and then let everything go, by the C function `unselect_all()`,
which writes no line. Typed or in a script it means the same (row D8). The word is read with
`kissing` and `stretch` and may stand after the deltas, after either flag word, after the
rot/flip words, after `local` and after `-anchor <x> <y>` (row O5). Without `<dx> <dy>` it is
refused: `xschem move_objects deselect` by the rejecter of issue 0266, `xschem move_objects
stretch deselect` and `xschem copy_objects deselect` with the sentence `"deselect" must follow
<dx> <dy>`; nothing is armed and no wire is taken (row O6). The word is the LAST word of the
line, as a session writes it: a line with more words after it (`xschem move_objects 40 0
deselect 1 0`, or a flag word after it; the same for `copy_objects`) is refused with the
sentence `"deselect" must be the last word of the line`, before anything is moved, armed or
taken (row O8; finding F4 of the closing read: the words after it were read by nobody, and
the object moved and did not turn). The sub-verbs `start`, `step`,
`end`, `abort` are not touched. A session writes the word on a move's line only: a drag with
Shift (a copy) keeps what it copied selected and has no word.

Nothing is added where the session's lines were right: a drag of an object that WAS selected
(row D5: no word), a click without a drag (row D6), a drag with Shift (measured, its lines
are what they were). A `u` after such a drag takes the move back and keeps the selection
the lines gave back: the Delete after it deletes the same device in the session and in the
replay (measured on the first cut, and again with the word by the closing read of this item:
its cases `d2x`, `dundo`).

## Limits

- **One line for each object the drag gave back**: thirty objects selected and another one
  dragged write thirty `xschem select ...` lines after the move's (row D9), fifty write fifty.
  With nothing selected before the drag there is none. Open 1.
- **A build from before this issue, given a log of this one, drops the word**: it carries
  the move out as its own line without the word (the object moves and stays selected, as with
  that build's own log) and reads the word as nothing else. Measured on two older builds
  (the receipt's `## Repair pass`: the same end as `xschem move_objects 40 0 kissing stretch`
  there, no sentence). A `xschem select ...` line after it then ADDS to the dragged object.
  The one form such a build refuses is the word before the deltas, which is not written.
- **The word typed while a wire is begun** (`w`, one click, then `xschem move_objects <dx>
  <dy> deselect` typed with something selected): the wire under way is given up, as
  `unselect_all()` does; the same line without the word keeps the wire. No session writes
  this (a drag cannot end while a wire is begun). Measured by the closing read; not built.
- **By number**, as the lines of the clicks of issue 2225: on a sheet whose objects stand in
  another order the lines select other objects.
- Pins that were selected before the press are not selected again by the drag itself, in the
  session or in the replay.
- **Ctrl held during the drag** is another gesture (the press adds the object and the whole
  selection moves); its lines are item RB's and are wrong on every build (the second
  reading's finding F2; a card in the receipt, not built here).
- A log written before this issue is run as it was (the dragged object stays selected); a
  log of the first cut of this item (`xschem unselect_all` after the move's line) replays as
  it did.

## Open (the user's to decide)

1. The selection after such a drag is written as one line for each object it gave back.
   Options: keep it (the commands that exist; long only when much was selected and something
   else is dragged); or one new command that names the whole list in one line (new syntax;
   not built).
