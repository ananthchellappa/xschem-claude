# 2371 — A command that failed is a comment as a whole in the session log

**STAMP:** `v1 claim=fixed tree=3f47e01f5 stamped=2026-12-21 fix=taken open=4`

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
* **A comment never takes the next line of the log with it.** The log is given again by
  `source`, which continues a comment over a backslash at its line's end: the comment of a
  text whose last line ends in an odd number of backslashes took the next live line of the
  log into itself, and that line did not run. `log_comment_text` puts one blank after such
  a comment, for every writer that goes through it. The pipe was clean (it joins such a
  line with the line after it and carries out their one command). **The lines of a result,
  of an error and of printed text had the same fault**: a variable set to `a` and a
  backslash in the Command window left `#= a\`, and that line took the live line after it;
  so did the line of an error and of a printed text that end so. Their one writer is the
  engine's (`log_output()`, `src/util.c`: every `xschem log_action -result` and `-error`
  passes it, whoever hands the text over, and the engine's own results too): it puts one
  blank after each of its lines that ends in an odd number of backslashes. A carriage
  return ends a line for that writer as it does for the log's reader: the blank also stands
  where a carriage return follows the backslashes (`#= a\`, a carriage return and the line
  end took the next line as before), and after a bare carriage return inside such a text
  the line's prefix (`#= `, `#! `) is written again. Before, what stood behind it was a
  live line at a replay: a result of `a`, a carriage return and a command ran that command.
  Both branches of the writer (the log as it is, and in the system's encoding); rows `N6`,
  `N7`, `X10`, `R10`, `Q10` of issue 2372's suite.
* **A bare carriage return inside a text is a line end of the comment.** For Tcl it is a
  blank inside one command; `source` reads it as a line end, so what stood behind it in a
  comment was a live line at a replay. `log_comment_text` puts its `#` after it too. A pair
  of carriage return and line feed reads as it did. The port reads a carriage return as a
  line end on the way in (its comment was two lines before).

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
* **A control-Z inside a text that raised, or in a line of a result, of an error or of
  printed text**: the replay ends at that place of the comment and says nothing (it
  answers that it ran); the lines after it do not run. The cure is the replay reading the
  file itself, which changes how every log is read; not built.
* **Only the comments and the lines of a result, of an error and of printed text are cured
  of the carriage return.** The comments are those of `log_comment_text` and the comment
  of a WHOLE typed text whose question was given up, which `typed_outcome_line` makes as
  one line (a carriage return of the text is a blank in it, and its final odd run of
  backslashes gets the blank; rows `D16` to `D18` of issue 2372's suite): until then a
  wire's command and `xschem reload` answered No, typed with line ends of a carriage return
  and a line feed, left the reload live and the log given again reloaded. **A live TYPED
  line is cured as well**: a carriage return that no line feed follows is written as a
  blank there (`typed_outcome_line`; rows `D19` to `D21` of issue 2372's suite), which is
  what Tcl took it for between two words: a wire's command, a carriage return and `xschem
  reload` is ONE command for Tcl, and a note runs on over a carriage return, where the
  log's reader made two lines of each and the second reloaded over the work. Inside
  braces or quotes the session's value held the carriage return and the replay's holds a
  blank (a line feed before); so it is after a backslash (before, the log's reader joined
  the two lines there: where the joined command then had a word too many, as a `set` whose
  value came in two words, the replay stopped at that line; a `lappend` went on with two
  words). **So are the lines that a door of a typed text writes**
  (`door_typed_first`; rows `D22` to `D25` of issue 2372's suite): the commands typed
  before it, live (a wire's command, a carriage return and `xschem reload`, then a door that
  was left: given again the log reloaded), and the door's own command where it was answered
  Yes (`xschem clear`, a carriage return and `schematic`: the log given again ended at
  `schematic`). And the comment of a tab's door that is refused as a LATER door of the
  text, which is made from that door's command as typed (`tab_door_in_typed_line`; rows
  `D26` to `D28`: `xschem load_new_window`, a carriage return and a file: the log given
  again ended behind the carriage return). What is left is a live line that the ENGINE writes: a property's text with
  a carriage return, set through a form (issue 2372's Limits), is read by the replay with a
  line end there.
* **A LIVE line typed in the Command window that ends in a backslash**: the command gets
  the backslash as its last word. Where it raises, the line is its comment. Where it takes
  the word (`lappend v a \`), the typed line is written as typed and a replay joins the
  line after it to it: the command is handed the words of that line, its own result's
  line where it has one (the list reads `a #= a \` after the replay). No comment takes a
  line any more; the live line itself is what is left. Not built.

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

Added after the first commit of this issue: every writer is handed two more commands,
a line that raises and ends in a backslash and a text with a bare carriage return before a
wire's command, and each log is kept with a live line RIGHT after the comment (an empty
line stood between them before, which hid the backslash). `T3` the helper's and the
declined comment's texts of both; `N1`, `N2`, `W1` to `W5` the lines of each writer; `G1`,
`G2`, `R1` to `R5`, `Q1` to `Q5` those logs given again: the line after the comment runs
and the wire behind the carriage return is not drawn; `N3` a line that ends in a backslash
on the pipe. The same through Execute TCL command: rows `X5`, `R7`, `Q7` of issue 2372's
suite. Red on the code before them: `T3`, `N1`, `N2`, `G1`, `G2` on every arm, and with a
display `W1` to `W5`, `R1` to `R5`, `Q1` to `Q5`. Mutants: the helper without its blank
(red: `T3`, `N1`, `N2`, `G1`, `G2`, `W1` to `W5`, `R1` to `R3`, `R5`, `Q1` to `Q3`, `Q5`;
the Command window's `R4`, `Q4` hold, its line of the error follows the comment); the
helper without the `#` after a carriage return (`T3`, `N1`, `G1`, `W1` to `W4`, `R1` to
`R4`, `Q1` to `Q4`; the port's rows hold).

One row of an existing suite changed with the code it reads: the row of
`tests/headless/test_selflog_grep_guard.tcl` that held the two readers' own text holds
their call of the helper.

The lines of a result, of an error and of printed text: rows `N4`, `N5` (the engine's
writer called by hand, and those lines given again, on every arm), `X7` (the three typed
in the Command window) and `R9`, `Q9` (their logs given again) of issue 2372's suite. Each
was red on the code before. Mutant: the engine's writer without its blank (red: each of
them).

## Open

1. **The part of a text that was carried out before it raised is not replayed** (Limits).
   To write the commands that came through as live lines the writer would have to know
   which command raised. Two ways: carry the text out command by command (it changes what a
   text of several lines is: a `return`, a `break` and a variable's scope behave otherwise),
   or read the line number out of Tcl's error report (it counts lines, not commands, and is
   absent for a raise inside a proc). Neither is built.
2. (Closed.) **A text whose last line ends in a backslash** took the log's next line into
   its comment: the helper puts one blank after it (What is built). Execute TCL command,
   where a text that ends so comes through, writes it without the backslash (issue 2372);
   the pipe joins the line with the next. The Command window's live line is in the Limits.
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
