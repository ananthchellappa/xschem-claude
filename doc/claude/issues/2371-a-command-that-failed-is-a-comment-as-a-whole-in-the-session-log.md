# 2371 — A command that failed is a comment as a whole in the session log

**STAMP:** `v1 claim=fixed tree=3f47e01f5 stamped=2026-12-21 fix=taken open=5`

A menu entry, a row of the Command palette or a line typed in the Command window whose
command has several lines raised an error. The session log got the mark of a failed command
before the first line and the lines after it as they stood: live. Now every line of such a
command is a comment. Suite:
`tests/headless/test_failed_command_is_a_comment_as_a_whole_2371.tcl` (registered, both
lists).

## What a designer did and saw

Two commands were tried at each writer. **C** is one construct of four lines whose second
line raises (`if {1} {` / `error boom` / `xschem wire ...` / `}`). **D** is two commands on
two lines, the first of which raises, so that the second was never carried out
(`error boom` / `xschem wire ...`).

| the command came through | the log held | that log given again |
|---|---|---|
| an entry of the menu bar | the mark before the first line, the later lines live | C: the replay ended at `error boom` and ran no line after it. D: it drew the wire the session never drew |
| a menu entry that keeps its own account | the same | the same |
| a row of the Command palette | the same | the same |
| a line typed in the Command window | the same, then the line of the error | the same |
| a text sent to the port, a text on the pipe | every line a comment | nothing of it was run, the replay went on |
| a key whose script raised | the mark and the script, which is one line | nothing of it was run |

With a display and with none the replay did the same. It said nothing in either case: a
log that ended early looked like a log that ended, and the wire that was drawn looked like
the session's.

## Why

Each of the four writers put its mark before the command's text and handed the result to the
log as it was. The log's writer does not look inside a text, so of a text of several lines
only the first line began with `#`. The readers of the port and of the pipe had the cure
already, each with its own copy of one substitution.

## What is built

* **`log_comment_text {mark own}`** (`src/xschem.tcl`) is the one maker of a command's
  comment. The text is cut at its ends. A text of one line reads as it always did. A text of
  several lines is its one command where it holds exactly one, a continuation is joined, and
  a `#` stands before every line that is left. It is `door_declined_text` with the mark as
  an argument, and **`door_declined_text`** is now a call of it: the declined comment reads
  as it did, line for line.
* Its callers for a command that raised: **`::menu_invoke_logged`**,
  **`menu_action_logged`** and **`::palette_line`** (`src/action_registry.tcl`),
  **`ciw_log_outcome`** (`src/ciw.tcl`). The Command window's line of the error follows the
  comment's last line, as it followed the first.
* **`xschem_getdata`** and **`stdin_repl_read`** (`src/xschem.tcl`) call it in the place of
  their two copies of the substitution.
* The engine's key table (`dispatch_input_action()`, `src/callback.c`) is left as it is: its
  scripts are compiled in and each is one line. Row K1 holds that.

## Limits

* **A text that did part of its work before it raised is a comment as a whole.** Of three
  commands on three lines where the third raises, the first two were carried out and are
  not replayed. Before, the first line was lost in the same way and the lines after it were
  live, the one that raises among them, so the replay ended there. A command of the text
  that writes its own line in the engine keeps the whole text out of the comment, as before:
  the writers add nothing where the engine wrote.
* Blanks around a failed command of one line are gone in its comment.
* A text that is one command under a note of its own is written as that command; the note
  is dropped, as the declined comment drops it.
* In the port's and the pipe's comment a continuation is one line now, where it was two
  commented lines.

## Rows

`T1` the helper's texts for a failed command (seven texts, and every line of every answer
begins with `#`); `T2` the same texts as declined comments, through the proc the doors call
(control); `K1` no script of the key table has a line break, with a check of the row's own
reading on an altered copy of the table; `N1` a menu entry's own writer with no display;
`N2`, `N3` the port and the pipe read as they did (control); `G1`, `G2` those logs given
again with no display; `W1` to `W4` the four writers on the display, each with C, D and a
command of one line, the Command window's line of the error after each; `W5` the port on
the display (control); `R1` to `R6` the logs given again with a display, `Q1` to `Q5` with
none: each runs to its last line, draws the wire after it and not the wire of the command
that raised; `Z` nothing left behind; `H` the test home and the pointer.

Red first on the sources before the change: `T1`, `N1`, `G1` with no display; those and
`W1` to `W4`, `R1` to `R4`, `Q1` to `Q4` with a display and under `--logdir`. The controls
were green before and after.

Mutants, each put into the built tree and taken out again: the old text back in
`::menu_invoke_logged` (red: `W1`, `R1`, `Q1`), in `menu_action_logged` (`N1`, `G1`, `W2`,
`R2`, `Q2`), in `::palette_line` (`W3`, `R3`, `Q3`), in `ciw_log_outcome` (`W4`, `R4`,
`Q4`); the helper without its `#` before the later lines (every row of a writer, `T1`,
`T2`); the port's reader and the pipe's reader with the mark alone (`N2`, `G2`, `W5`, `R5`,
`Q5`; `N3`, `G2`, `R6`); the helper without the cut at the ends (`T1`, `T2`).

One row of an existing suite changed with the code it reads: the row of
`tests/headless/test_selflog_grep_guard.tcl` that held the two readers' own text holds
their call of the helper.

## Open

1. **The part of a text that was carried out before it raised is not replayed** (Limits).
   To write the commands that came through as live lines the writer would have to know
   which command raised. Two ways: carry the text out command by command (it changes what a
   text of several lines is: a `return`, a `break` and a variable's scope behave otherwise),
   or read the line number out of Tcl's error report (it counts lines, not commands, and is
   absent for a raise inside a proc). Neither is built.
2. **A text whose last line ends in a backslash** takes the log's next line into its
   comment. The live line of such a command does the same to the next line, so the cure is
   not the comment's alone. One blank after the backslash in the helper and in the live
   writers, with a row each.
3. **The last line of a text sent to the port is read only where a line end follows it.** A
   command of one line sent with none was not carried out and left no line (found while
   writing row `N2`; `xschem_getdata` reads whole lines). A branch at the end of the text
   in the reader and one row.
4. **The key table's scripts cannot be read from a script.** Row K1 reads them in the
   engine's source. The smallest way to read what is compiled in is one more answer of
   `xschem bindings` that lists each row's script; nothing but that row would call it.
5. **`tests/headless/test_stdin_tcp_log.tcl` is in no list of the regression driver**, so
   its rows of the port and the pipe gate nothing. Rows `N2`, `N3`, `G2` and `W5` hold the
   forms here. To register it, its fixed folder under `/tmp` has to become a scratch folder
   and its rows need a session log, which only the `--logdir` arm gives.
