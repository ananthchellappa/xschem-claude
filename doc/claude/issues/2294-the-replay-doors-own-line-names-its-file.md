# 2294 — Replay door: its own line names the file; the Execute TCL dialog asks the door's question

**STAMP:** `v1 claim=fixed tree=971122bfe stamped=2026-12-14 fix=taken open=1`

Item C, part 2, of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`: thing (7) of the card `session-log-door-lines-that-still-do-not-replay-as-the-session-went` (open card 20, `build`: the card's own recommendation, taken under the user's words of 2026-12-10), and issue 2240, Open 4 (a) (the option `ask-there-too`, given to this item by the driver). Receipt: `doc/claude/left_1915_batch/receipts/R14-C-fix.md` (`## Part 2`).

## What a user did and saw

Measured on the tree as it stood (suite `test_replay_door_writes_its_file_2294`, red first;
suite 2240, rows `X1` and `X2` turned and red first).

- Tools > `Replay action log...` whose replay came back wrote the entry's command,
  `replay_action_log_dialog`, which names no file: that session's log, given again, opened
  the file chooser and waited. The chooser LEFT wrote the same live line.
- The same entry in the command palette wrote no line: the log given again ended without
  what the replayed file drew.
- The door's three commands evaluated in Tools > `Execute TCL command` over unsaved work
  ran the file with no question.

## What it does now

- `replay_action_log_dialog` writes the door's own line where a hand gave it by the menu,
  by the palette or as the ONE command of a line typed in the Command window
  (`replay_dialog_press`, `replay_dialog_line`): `replay_action_log_run <file> <bytes>
  <checksum>` as a Tcl list (the record: below) once the replay began (`replay_door_began`: a replay that stopped at a line began; one
  refused at the door's question did not). The chooser left, or a file that cannot be read,
  leaves `# declined: replay_action_log_dialog` (the menu and the typed line; the palette
  leaves nothing, as before).
- Where the session ENDS inside the replay the palette gave, or inside the replay of the
  door typed alone, the line written first (`replay_quit_line_under_way`, issue 2233) is the
  same line with the file: the dialog notes who gave it (`replay_dialog_press`) for the
  length of its replay. The typed road wrote the typed command with no file there (row
  `T5`, measured red first).
- THE DOOR'S LINE SAYS WHICH LOG THE SESSION REPLAYED. The line named the file alone, and a
  name stands for another file later: a session's log is one of ten names
  (`init_action_log()`, `src/util.c`), the log a session writes grows, a file is edited or
  removed. Measured on 2026-12-14 on the part as it first stood (rows taken red on
  it before the cure): a log whose door's line named `Xschem.log.3`, given again when that
  name held another session's log, carried out that session's lines and its `xschem save`
  wrote `tb.sch` (155 bytes for 119); a copy of a log that had replayed itself carried out
  the lines written after the replay a second time (3 wires for the session's 2); a named
  file that was gone was said and passed over. Now the line holds two more words, the count
  of the bytes the session read and their checksum (`replay_log_record`, taken as the
  file's lines begin to run). As a line of a log that is being given again
  (`replay_action_log_run` asks the door's flag, `replay_files_under_way`) it is carried
  out only where the named file still BEGINS with those bytes (`replay_log_check`), and
  only those bytes are read (`replay_log_prefix`: a copy of them in `XSCHEM_TMP_DIR`,
  removed after, where the file has grown). In every other case the replay STOPS at the
  line with one sentence that names the file and says that it is not the log the session
  replayed, with the reason: the file is not there, cannot be read, is shorter, or begins
  with other bytes. A line that holds no record (a log of an xschem older than the record,
  a line written by hand) stops the replay too, and its sentence says what is known: `it
  cannot be told whether that file is the log the session replayed (the line holds no
  record of that log's bytes)` (row `E2`; it said that the file is not that log). No later
  line is carried out. By hand or from a script the
  command with no record reads the whole file as before; with a record it is held to it.
  A file the door's chooser gives inside a replay (a line `replay_action_log_dialog` of an
  older log: the chooser opens and a person answers it) asks no record: it is that
  person's choice then (row `G2`).
- THE COPY OF A LOG'S FIRST BYTES IS A FILE THAT IS NEVER WRITTEN THROUGH A NAME THAT IS
  THERE, AND NONE IS LEFT BEHIND. The engine reads a file: the quit line's question, the
  stop's sentence and the test of a line typed by hand ask Tcl for the file and the line
  of the command under way, so the recorded beginning is not carried out from memory. The
  copy's name can be told beforehand (the process's number and a count); it is opened with
  the flags that refuse a name that exists, a link too, for the owner alone (`{WRONLY
  CREAT EXCL}`, 0600), and the next name is tried where one is refused. Measured on
  2026-12-14 with a link placed under the next name: the link's target held the log's
  first bytes after the replay, and the link was removed in the copy's place; now the
  target keeps its bytes and the link stays (row `C3`). Where xschem ENDS inside the
  replay of such a copy (`xschem exit closewindow force` or `exit` as a line of the
  recorded beginning) one file `replay_<pid>_<n>.log` stayed in the temporary folder; now
  every copy noted is removed before the process ends (`replay_log_copies_remove`, called
  by the `exit` that `replay_quit_arm` puts in place; rows `C1`, `C2`).
- THE CHECKSUM is Adler-32 over the bytes, worked out in Tcl with `binary scan` and `expr`
  (`replay_log_sum`). The reason: the line must be readable by every Tcl this tree runs on,
  and by another build than the one that wrote it; Tcl 8.4 and 8.5 carry no checksum
  command (`zlib` came with 8.6; md5 and crc32 are packages that may not be there). With
  the count of bytes it tells one log from another; it is no proof against a file made to
  deceive. Row `K1` holds it to the published value for a known word and, where the Tcl
  has `zlib`, to that command's number.
- A LOG THAT IS BEING REPLAYED IS NOT REPLAYED AGAIN INSIDE ITSELF (`replay_of_itself`, asked
  by `replay_action_log` and `replay_action_log_run`). The session's own log is the
  chooser's first answer, so a session that replayed its own log holds a line that replays
  the file it stands in. Given again, that line began the same file again and again, to
  Tcl's limit of nested calls (measured: 248 wires more, row `S1`). The FILES are compared
  (`replay_file_id`: the device and the file's number, so a link to the log is the log;
  it was the name). The door's own line that names a BEGINNING of the file shorter than
  what is being read is carried out: that is what the session replayed, and it ends (rows
  `S1` to `S3`: the log itself and a copy of it end as the session did). Any other line
  that replays the file it stands in (the older command typed, a link) is not carried out,
  one sentence says so, and the replay goes on with its next line (row `L1`).
- THE DOOR TYPED IN THE COMMAND WINDOW writes its own line with the record
  (`replay_door_typed_line`): alone on its line, in the place of the typed one (rows `T6`,
  `T7`); inside a typed line of several commands the line is taken apart at the door
  (`door_typed_given_up`, issue 2296; rows `T8`, `T9`). A door that did not begin (the question answered No,
  a file that cannot be read) is the comment `# declined: replay_action_log_run`.
- THE OLDER COMMAND TYPED BY HAND (`replay_action_log <file>` in the Command window, outside
  a replay) writes that same line (`replay_door_typed_line`, given the typed command's
  name): the record is taken before the file's lines run, and the door's line stands in
  the place of the typed one (rows `O1`, `O2`); inside a typed line of several commands
  the line is taken apart at the command (row `O5`); a session that ends inside the file
  writes the door's line first (`replay_quit_line_under_way`; suite 2233 row `W3`), and
  where the file's quit line is answered Cancel the door's line is the live line (suite
  2229 row `L1`). The typed line named the file alone. Measured on 2026-12-14: that log
  given again after the name stood for another file (two wires and an `xschem save`)
  carried them out, 3 wires for the session's 2, and wrote `tb.sch`, 161 bytes for 119.
  Now the replay stops at the line, nothing of the other file is carried out and the
  sheet's file keeps its bytes (row `O4`). A file that cannot be read has no record: the
  typed line is the comment of a line that failed, as before.
- THE OLDER COMMAND GIVEN IN THE EXECUTE TCL DIALOG (`replay_action_log <file>`) is armed as
  the Command window arms it (`replay_action_log_asks`, issue 2229): a quit line of the
  file asks the questions of File > `Quit Xschem` (it ended xschem with no question:
  measured, the process ended and left `tb~.sch`), an ASE-L session's `Save State?` comes,
  and `xschem exit force` over work that was unsaved before the replay is refused with its
  sentence (it dropped the sheet). Suite 2229 row `T7`, suite 2240 row `X3`.
- AFTER A REPLAY THE WINDOW SHOWS THE SHEET. A replayed line that does not draw for itself (an
  undo of a delete) left the window as it was: measured, 39967 pixels differed from a
  redraw. The window in front is drawn once when the outermost replay ends, at the one
  seam the menu's door, the typed command and a script share (`replay_action_log`; rows
  `W1`, `W2`: 0 pixels differ).
- `replay_door_by_hand` counts the Execute TCL dialog's own evaluation as a hand's
  (`replay_door_tclcmd`): the door's one question is asked there; `No` carries out nothing.
  A timer's call while the dialog's text waits is a script's, as at the Command window.

## Limits

- A typed line that holds the door AND other commands is written as typed (row `G1`): given
  again it opens the chooser. A key that a Tk binding gives to the dialog writes nothing.
- The Execute TCL dialog writes no line of its text (older): after `No` nothing is in the log.
- A `replay_action_log <file>` line that a kept log already holds is carried out as before,
  with no record: given again it reads what stands under that name that day. Such a line
  is in a log written before 2026-12-14, in one written by hand, and where the older
  command was typed inside `if`, `catch` or a proc (its place in the typed line is not
  certain, and the line stays as typed). A line written by hand that gives a file to the
  DOOR needs the record, or the replay stops at it.
- The session's own log given to the door again and again doubles what it carries out at
  each turn: a turn carries out the log as it stands, the earlier turns' lines included
  (measured on 2026-12-14 with a log of one wire: 2, 4, 8, 16 wires after the four
  turns). It always ends.
- A typed line of several commands in which the door's place is not certain (the door
  named twice, inside `if` or a proc) is written as typed, with no record: that log given
  again stops at it with the sentence of a line without a record.
- The record is of the bytes, not of what they do: a log whose lines name other files
  (sheets, a `source`) replays those as they stand that day, as every replay does.
- The window in front at the replay's end is the one drawn. With separate windows, a
  window the log worked in that is NOT in front when the replay ends keeps what it showed
  until its next redraw (driven: a delete undone there by the log, the main window in
  front at the log's end: 41556 pixels of that window differ from a redraw; with that
  window in front at the log's end: 0). What brings the sheet into such a window: the key
  `f` or a wheel notch in that window; a click in it, the pointer over it and a restore
  of the window do not (measured on 2026-12-14). With tabs such a sheet is drawn when its
  tab comes in front.

## Open (the user's to decide)

1. OPEN, the user's by name: a key that a user binds to the action is not asked (issue
   2240, Open 4 (b)). Not built, not decided here.

## Tests

`tests/headless/test_replay_door_writes_its_file_2294.tcl` (display arm only): rows
`R2294-M1` to `M6`, `P1` to `P5`, `T1` to `T9`, `O1`, `O2`, `O4`, `O5` (the older command
typed), `C1` to `C3` (the copy), `S1` to `S3`, `N2`, `E1`, `E2`, `L1`, `K1`,
`W1`, `W2`, `G1`, `G2`, `Z`. Turned: `test_replay_door_asks_once_over_unsaved_work_2240` rows `X1`,
`X2` (they read the count of `ask_save` calls and the keyboard's place too), new row `X3`,
row `A9` (its file's line carries the record); `test_replayed_quit_line_asks_2169` row
`X6`; `test_typed_replay_asks_at_quit_line_2229` rows `T7` and `L1` (the older command
typed leaves the door's line with the record); `test_session_ending_in_replay_writes_line_2233`
row `W3` (the same, where the session ends inside the file);
`test_replay_says_refused_run_lines_2195` row `U1` (its file's line carries the record).
