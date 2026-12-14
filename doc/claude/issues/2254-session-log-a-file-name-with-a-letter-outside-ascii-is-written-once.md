# 2254 — Session log: a file name with a letter outside ASCII is written once, where xschem's encoding is not UTF-8

**STAMP:** `v1 claim=fixed tree=fb0fa086e stamped=2026-12-13 fix=taken open=2`

Item C of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `session-log-a-letter-outside-ascii-in-a-logged-file-name-is-encoded-twice` (card
O23 of the second batch's open cards), answered `build` under the user's words of
2026-12-10, "just go with your recommendation for all". First written down in issue 2233
(its Limit). Receipt: `doc/claude/left_1915_batch/receipts/R14-C-fix.md`.

## What a user did and saw

The card: the session log's writer writes a letter outside ASCII twice encoded (`wiré.log`
is written `wirÃ©.log`), so a logged line that names such a file cannot be given again.

**Measured first, the card's "Today" holds only where xschem's own encoding is not UTF-8.**
In an xschem started from a shell whose locale is UTF-8 (the user's start line; `encoding
system` answers `utf-8`) the name is written once today: a letter typed in the Command
window, a name the disk gave, a line a script logs, each is the letter's two bytes in the
file, and the log given again finds the file. The fault is in an xschem whose encoding is
ISO 8859-1: one started with `LC_ALL=C` or `LANG=C`, and EVERY XSCHEM THAT ANOTHER XSCHEM
STARTS, because `src/xschem.tcl` sets `env(LC_ALL)` to `C` for its children. That is how
the suites, and the reader who found this, start their second xschem.

Why: Tcl holds text as UTF-8 whatever the system's encoding is, and the log's writers put
those bytes into the file as they were; a replay reads the file with `source`, in the
system's encoding. In such an xschem a file `wiré.log` (two bytes on disk for the letter) is
two letters, `Ã©`; each was written as two bytes more; read back, the name was four
letters, and the door said `# replay: cannot read action log {<that name>}` (the second
reader of issue 2233's last pass measured it, finding F2).

## What it does now

Where the system's encoding is not UTF-8, a line of the session log is written in the
system's encoding: `source` reads back the text that was written, and the file holds a
name with the bytes the disk has for it, once. Measured in a second xschem started with
`LC_ALL=C` (rows `N1`, `N1b`, `N2`, `D1`): the lines `xschem load <folder>/wiré.sch`,
`replay_action_log_run <folder>/wiré.log`, a line of the Command window's writer and a
result's comment line each hold the two bytes of the letter; a line typed in the Command
window the same. That log given again in a fresh xschem: the line that gives the second
log to the door finds the file and its wire is drawn (row `N3`); given again in an xschem
whose encoding is UTF-8 the sheet is loaded with its device and both wires are drawn (row
`N4`): the log names its files as the disk has them, whatever the encoding of the xschem
that wrote it.

Where the system's encoding is UTF-8 nothing is converted and nothing is asked: every byte
of the file is as it was (row `N5`). The reader is not changed: a log written before is
read as before (row `N6`). (`log_external()`, `log_put()`, and the three writers
`log_action()`, `log_action_noecho()`, `log_output()`, `src/util.c`.)

## Limits

- **In an xschem whose encoding is not UTF-8 `xschem load` cannot open a sheet whose name
  holds a letter outside ASCII, with or without a log** (older; found here; not built):
  the engine hands Tcl's text to the C library as it is, so the name it asks the disk for
  is not the file's. The log now NAMES the file rightly, and the load of the replayed line
  still gives an empty sheet of that name there (row `N3` reads no device; row `N8` pins
  the same for a script's own load). Files that Tcl itself opens (the log a line gives to
  the door, a `source`) are found. In an xschem whose encoding is UTF-8 the load works. Open 1.
- A text that the system's encoding cannot hold (a letter typed through Tk that has no
  place in ISO 8859-1, such as a capital omega) is written as before, byte for byte: the
  whole line, when the text does not come back from the conversion as it went in (row
  `N7`). Read back there it is other letters, as before.
- The first lines of the log (`# launch:`, `# cwd:`) are written as before; they are
  comments.
- A log written BEFORE this issue by an xschem whose encoding is not UTF-8 holds the
  doubled bytes and still names no file (row `N6`): the replay loads an empty sheet of
  that other name, or says `cannot read action log`, and loses nothing, as before.
- The length of a line is taken from a write to the null device: `/dev/null` under
  `__unix__`, `NUL` elsewhere (`log_external()`, `src/util.c`). Where it cannot be opened
  nothing is converted and the line is written as before this issue. The other arm was
  not run here.
- In the kind of xschem where the fault was, a replayed `xschem load` or `xschem saveas`
  of such a name still does not find or make the file (the engine's own opens: Open 1);
  the log's name is right, and the same log given to an xschem whose encoding is UTF-8
  finds the file.

## Open (the user's to decide)

1. **`xschem load` of a file with a letter outside ASCII in an xschem whose encoding is not
   UTF-8** (the first Limit; older; general: every C-side open of a name Tcl gave).
   `look`: size it (where the engine opens files by a name from Tcl). `leave`: start
   xschem in a UTF-8 locale. Recommended: `look`.
2. (confirm) The cure is in the writer, as the card says, and only where the encoding is
   not UTF-8. The other reading: read every log as UTF-8 (`source -encoding utf-8`), which
   would also change how a log written before is read.

## Tests

`tests/headless/test_log_writes_name_once_2254.tcl`, registered in both lists. Every row is
a second xschem started with `LC_ALL` set for it (`C`, or `C.UTF-8` for the guards), without
a display, so rows `N1` to `N8` run on every arm; row `D1` types a line in the Command
window of a second xschem on a display. Rows `N4` and `N5` need this xschem's own encoding
to be UTF-8 (the name the suite puts on the disk) and print a `skip:` line else.
