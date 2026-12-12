# 2234 — The line of a way down names the view and the copy of a bussed block

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-11 fix=taken open=4`

Item RC of the second batch of the twelfth round of `doc/claude/left_1915_batch/`: the card
`older-the-session-log-the-line-of-the-descend-form-names-neither-the-view-nor-the-copy-of-a-bussed-block`,
option `build` ("The log's line names the view and the copy, and holds the name so that a
replay reads it as a name"). First written down as card G-5 of issue 2177's item. Receipt:
`doc/claude/left_1915_batch/receipts/R12-RC-fix.md`; probes and logs in
`/home/analog/gbs15/R13/RC/` (`p1/` is the measurement of the code before).

## What a user did and saw

A session started with `--logdir`. In the form `Descend into x1` the View list is set to a
second schematic of the cell, `Edit`, `OK`; a wire is drawn there and saved. Then the form
on a bussed block `xb[1:0]`, the second copy, `OK`. The log is given to a fresh xschem
(Tools > `Replay action log...`).

Measured on the code before this issue (`p1/out.txt`, and the rows of the suite, red there):

- the log held `xschem descend -inst x1` for the way down through the second schematic: no
  word of the view. The replay went into the cell's DEFAULT schematic, drew the wire there
  and saved it: the edit was in ANOTHER FILE than the session's, and the second schematic
  was as before;
- the log held `xschem descend -inst xb[1:0]` for the bussed block, from the form and from
  the way down that asks the box `input instance number` alike: no word of the copy, and the
  name bare. The replay stopped there
  (`invalid command name "1:0"`: `[1:0]` is read as a command), one level too high;
- the same bare name in `xschem descend_symbol -inst xb[1:0]` (into the block's symbol).

## What it does now

**The line names what the session took, and holds the name as a name.**

`xschem descend [-own] -inst <name> [1] [-copy <n>] [-view <file>] [-mode edit|read]`

- `-copy <n>`: the copy of a bussed block that was entered (1 the leftmost), whether the
  form `Descend into ...` gave it (Edit > `Push schematic`, its `Iteration:` list), the box
  `input instance number` of a way down without the form, or ASE-L's way home. A replay goes
  into that copy and asks no box.
- `-view <file>`: the schematic the form's View list gave in place of the block's default
  one, the file as the form gave it. A replay goes into THAT file, so an edit after it lands
  in the file the session edited. A way down into the default schematic writes no `-view`,
  and its line reads as before.
- `-mode edit` or `-mode read`: the mode the form went down in (its `Edit`, its `Read
  only`). A replay makes the sheet below editable or read-only as the form did, whatever
  the start's own mode is (the setting `descend_readonly`, which the user's start sets):
  an edit the session made below is carried out (rows R2, R3; before, the replay stopped
  there: `schematic is read-only`). With `-mode` the title's number `1` stands right
  behind the name, so that an xschem built before this issue, which reads the word behind
  the name as that number, reads a number and goes down as it always did. A way down that
  is not the form's (the key, the menu's `xschem descend -fallback`, a trip) says no mode:
  it is the start's, at the session and at the replay. A way down made by the line itself
  (a script's call, the line typed again) writes the line with its mode (row R1).
- The name and the file are written as list words: `x1` stays `x1`, `xb[1:0]` is written
  `{xb[1:0]}`, a path with a blank is put in braces. The line into a symbol is
  `xschem descend_symbol -inst {xb[1:0]}`.

So the session above writes, for its ways down by the form,
`xschem descend -inst x1 1 -view <the second schematic's file> -mode edit` and
`xschem descend -inst {xb[1:0]} 1 -copy 2 -mode edit`, and for the way down that asks the
box `xschem descend -inst {xb[1:0]} -copy 2` (row W1); through the form on a cell kept as
library/cell/view, into the third copy of `xn[2:0]` on its view `schematic_b`:
`xschem descend -inst {xn[2:0]} 1 -copy 3 -view <.../mblk/schematic_b/mblk.sch> -mode edit`
(rows V1, F2).

**A fresh xschem given that log ends where the session ended**: the level, the sheet, the
copy, with no stop and no box; and the schematic files on disk are the session's, byte for
byte (rows W4, W5, V2, V3: the edit made in the second schematic is in that file, the
default schematic holds only what the session drew in it).

A `-view` whose file is not there opens nothing and raises, so a replay stops there with
`xschem descend -inst x1: the schematic this line names is not there (<file>); nothing was
opened`. (The way down without this check stands one level down on an empty sheet of that
name, where an edit of the replay would make the file.) `-view` or `-copy` with no word
behind it raises `xschem descend -inst: -view needs a file` / `-copy needs a number`.
A copy the block's bus does not have is not entered (before the repair pass the leftmost
copy was, silently): `xschem descend -inst xb[1:0]: this line names copy 3 and the block has
2 copies on this sheet; nothing was opened` (row A10).

A line written before this issue is read as before: `xschem descend -inst x1` goes into the
default schematic, and the first word behind the name that is none of `-copy`, `-view`,
`-mode` is still the title's number. The line after `Yes` at the own-schematic question (issue 2119)
carries the copy too: `xschem descend -own -inst {xo[1:0]} -copy 2` (row A8).

Functions: `descend_log_line()` (new) and `descend_schematic()` in `src/actions.c`;
`descend_symbol()` in `src/save.c` (its line goes through `descend_log_line()`); the branch
`descend` of `scheduler()` in `src/scheduler.c`; `hi_descend_finish` in `src/xschem.tcl`
(it hands its mode to the line through the one-shot `hi_descend_mode`, as the view goes
through `hi_descend_view_path`). Suite:
`tests/headless/test_descend_line_names_view_and_copy_2234.tcl` (every arm: rows A read the
line; rows W and V are a session in one xschem with a session log and a replay in a fresh
one; on a display rows F open the form `Descend into xn[2:0]` itself, set its `View:` and
`Iteration:` lists, `Edit`, `OK`, and read its line from the log's file where the session
log is on; rows R are a session and a replay in an xschem whose ways down are read-only).
Row G2177-L3 of `test_ase_trip_home_takes_its_sheet_2177`, two rows of
`test_selflog_grep_guard` and row F2119-L-form of `test_own_schematic_taken_is_logged_2119`
(the form's line after `Yes`: `xschem descend -own -inst x9 1 -mode edit`) were turned.

## Limits

- A log written BEFORE this issue holds the bussed block's name bare and no copy or view. It
  replays as it did: the stop at `xb[1:0]`, the default schematic for a view. Nothing reads
  the old lines another way.
- The view is the file's path as the session had it. A log replayed where that file is not
  (another machine, a library moved) stops at the line with the sentence above.
- A line `xschem descend -inst {xb[1:0]}` with no `-copy` (written by hand) asks the box,
  as before.
- Only the form's way down says its mode. The context menu's `Descend schematic (edit)`
  (it goes down and then makes the sheet editable) writes the bare line: in a start whose
  ways down are read-only its replay goes down read-only, as before (Open 3).
- In an xschem built before this issue the form's line goes down as the line without the
  words does (measured on the code before the batch,
  `/home/analog/gbs15/R13/RC/rp/out_before.txt`, rows d1, d2, d5): into the default
  schematic, in the start's mode; a bussed block's box is asked. A line with `-copy` or
  `-view` and no `-mode` (the way down that asks the box) is read there with the title's
  number 0 (that build's `-inst` arm reads the word behind the name with `atoi`).
- `-view` is read where the name is given (`-inst`); the selection's form `xschem descend
  <n>` is as it was. A way down that took the cell's own schematic (`-own`, issue 2119)
  writes no view: `-own` says which schematic it was.
- A way down into a block with no name writes `xschem descend`, as before.

## Open (the user's to decide)

1. CONFIRM. The view is written as the FILE the form gave (a full path). The alternative:
   the view's NAME (`schematic_b`), looked up again at the replay; it would follow a
   library that moved, and a second schematic that is no named view (a file a copy's own
   `schematic` attribute names) has no name to write.
2. CONFIRM. A line whose view's file is not there raises and opens nothing; the replay
   stops with one sentence. The alternative: go down as the bare way down does today (one
   level down, an empty sheet of that name, `load-failed`).
3. OPEN, older. The form's way down says its mode since the repair pass (ruled by the
   driver at the second reading). The context menu's `Descend schematic (edit)` does not:
   in a start whose ways down are read-only a replay of it goes down read-only and stops
   at the first edit below with `schematic is read-only`. Options: `name` (that way down
   says `-mode edit` too), `leave` (today).
4. OPEN, older. A bussed block's line of a log written before this issue stops a replay.
   Options: `read` (the replay reads a bare `-inst xb[1:0]` line of an older log as a
   name; it still would not know the copy), `leave` (today).
