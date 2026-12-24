# 2387 — A text sent to the command port is carried out once, also when its client closes while the text waits

**STAMP:** `v1 claim=fixed tree=5b01cb08e stamped=2026-12-23 fix=taken open=4`

A program that drives xschem through the command port (`xschem_listen_port`) sends a text, and
xschem carries it out, answers and closes the connection. Where the text WAITS (for a run in
the foreground, in a `vwait`, at an `update`) and the program closed its connection, or only
its sending side, in that time, xschem carried the same text out again inside the wait, and
again inside that one. Now the text is carried out once. Suite:
`tests/headless/test_port_message_runs_once_2387.tcl` (registered, both lists).

## What a client did and saw

A client in a second process connects to the port and sends a text of two commands: the first
counts its own runs and waits in a `vwait`, the second counts the ends. While the text waits
the client closes its socket (or closes only its sending side and goes on reading, as `nc -N`
and a `shutdown` of the write side do, and as a client does that gives up after its own time
limit).

- The text was started again at once, inside its own wait, and that repeat waited and was
  started again in turn: as often as the text itself allowed. The suite's text stops waiting
  at its sixth run, and ran six times.
- When the waits ended, the innermost repeat answered and closed the connection. Each of the
  others then failed in the background with
  `can't read "xschem_server_getdata(line,sock...)": no such element in array`
  (with a display that is Tk's error box).
- A client that had closed only its sending side read the answer of the innermost repeat
  (`ran 6 ended 1` where one run would have answered `ran 1 ended 1`).
- Where the text's wait is a run (the text calls `simulate` for a simulator that runs in the
  foreground), every repeat started the simulator again. A text that stops at its sixth run, sent by a
  client that closed its sending side at once: the simulator (a stand-in) was started five
  times, all five under way at once in the one window, and the client read `ran 6` a few
  milliseconds after it had sent, before any of the runs had ended. Now the simulator is
  started once and the client reads `ran 1` when that run has ended.
- A text that does not wait was carried out once, whatever the client did.

The cause: the port's reader (`xschem_getdata`) kept its file event on the socket while it
carried the text out, and kept the text. A socket whose other side has closed is readable (it
reads as ended), so every turn of the event loop inside the wait entered the reader again for
the same connection, and the reader carried out what it held.

## What it does now

- **One text per connection, carried out once.** The reader takes its file event off the
  socket before it carries the text out. It answers and closes after one text anyway, so it
  has nothing more to read there.
- **A client that closed only its sending side reads the answer** of the one run.
- **A client that has gone gets no answer, and nothing is said or raised for that.** Measured
  on a plain socket and in the suite: after a client's close the one write of the answer, its
  flush and the close raise nothing. Where the socket is already reset when the answer is
  written (the text itself had written to its own connection after the client had gone) the
  flush fails with `error flushing "sock...": broken pipe`; before, that was a background
  error, and the socket and its three entries of the port's array stayed for the rest of the
  session. Now the socket is closed and the entries go all the same.
- **Another connection is served inside the wait, as before**: it has a socket and a file
  event of its own. A second client's text is taken in and answered while the first one's
  waits.
- **The session log holds a text that waited once, also where another text was carried out
  in its wait.** "A line was written" is ONE flag for the program: a text clears it when it
  begins (`xschem log_action -reset`) and asks it when it has come back
  (`xschem log_action -emitted`), and writes its own text only where no command of it wrote a
  line. A text of the port that is carried out inside another text's wait cleared the flag
  and raised it with its own line, for the text around it. Now a text of the port that
  begins while another text handed in line by line is under way (the port's, the pipe's,
  `--command`'s: `::script_text_depth` counts them) notes what the flag said before it clears
  it, and puts that back when its own line is written, as a menu pick made inside another
  does (issue 2327; `menu_pick_inside_end`). The order of the two texts' lines in the log is
  the order in which they ENDED: the text carried out inside the wait comes first. A log
  given again carries them out one after the other in that order, so where both texts set
  the same thing the replay ends on another value than the session did. Measured: a text
  `set ::ord 1`, a wait, and in that wait another connection's `set ::ord 2`: the session
  ends with 2, and the log holds `set ::ord 2` and then the waiting text, so the log given
  again ends with 1. (Before this issue the log held `set ::ord 2` alone: given again it
  ended with 2, and the waiting text did not act at all.) Three texts, each carried out in
  the wait of the one before, are each in the log once, the innermost first (row L9).

  | What happens in the wait of a text of the port (session log on) | its own line, before this issue | with the file event taken off, the flag not noted | now |
  |---|---|---|---|
  | nothing; the client reads | 1 | 1 | 1 |
  | another connection's text is carried out | 0 | 0 | 1 |
  | the same, and the waiting text's client has closed | 1, for a text carried out five times | 0 | 1 |
  | nothing; the client has closed | 1, for a text carried out five times | 1 | 1 |
  | the text's first command wrote its own line; a connection that sends nothing comes and goes | the command twice: its own line, then the whole text | the same | the command's line, once |
  | a line is written by something that is no text (a timer's script) | 0 | 0 | 0 (see Limits) |

  A log of the last column given again in a fresh xschem carries the texts of the first
  four lines out once each (row L8 for the second line). Of the fifth line's text it
  carries out the command that wrote its own line, alone: the rest of that text is not in
  the log. The sixth line's text is not in the log and does not act.
- Nothing else changes for a client: the answer, issue 2376's rule for a switch that does not
  arrive (the text is still the message under way after its wait), `puts` given back by the
  one rule of issue 2267.

## Limits

- **One connection carries one text.** What a client sends on its connection after xschem has
  read its text is not read. For a text that does not wait that is older: of a message that
  arrives in two pieces the first piece is carried out and answered, and the second is not
  (row T1). For a text that WAITS it is new: before, a second text sent on the same
  connection during the wait was carried out, at the price of the first one a second time
  and a background error, and the client read the second's answer. Now the first is carried
  out once, the second never, and the client reads the first's answer (row A5).
- Two more shapes of a message in pieces, older and the same before and now (measured, no
  row): a first piece that holds no whole line (bytes, no newline, nothing after) makes the
  reader carry out the empty text, answer nothing and close, and the bytes are never carried
  out; a first piece that ends inside a command has its whole commands before that one
  carried out, and the answer is Tcl's `missing close-brace`.
- **The log's flag is still one for the program.** What is cured is a text of the port that
  begins inside a text of the port, of the pipe or of `--command`. Not cured, each measured
  with a session log:
  - a text of the port waits and a line of the pipe is carried out in its wait: the pipe's
    line is in the log, the port's text is not;
  - a text of the port waits and a line typed in the Command window is carried out in its
    wait: the same;
  - a line of the Command window waits and a text of the port is carried out in its wait:
    the port's text is in the log, the Command window's line is not;
  - a text of the port waits and a pick of a menu is made in its wait (measured with a tick
    of Options > `Transparent SVG background`): the pick's line is in the log, the port's
    text is not. And where the pick brings a form (Tools > `Search`) and a second text of
    the port is carried out while that form is up: the second text's line and the pick's
    are in the log, the first text's is not. Both the same before this issue;
  - a line that something which is no such text writes in the wait (a key of the hand, a
    timer's script, a report of another window) counts for the text that waits: it writes
    none of its own (the table's last line).

  The other way round holds as a side effect: a line of the pipe that waits with a text of
  the port carried out inside it is written, as is the port's text. That was measured once
  with a probe that feeds the pipe's reader from a file; no row holds it (the suite's
  fixture has no pipe of its own to feed).
- **A text that takes a copy in hand and then waits, another connection's text in that
  wait, then the key `u`.** Measured on a display with a session log: a text of the port
  `xschem paste`, a wait, a last command; in the wait a second connection's text; then the
  key. The session gives the copy up. The log holds the waiting text's line after the other
  text's, and for the press a comment (`# undo: what was begun is given up, ...`) where a
  press with nothing else in the wait is written as `xschem undo`. That log given again
  ends with the copy in hand, and the next click there puts a device down: not the sheet
  the session ended on. Before this issue the waiting text's line was not in the log at all
  (its other commands were lost with it), the press was the same comment, and the log given
  again ended on the session's sheet. Why: the `xschem log_action -reset` that begins the
  second text calls `hand_start_event()`, which ends the wait for the line of the start;
  the waiting text's line, written when that text has ended, is no longer taken for the
  start's line (`hand_start_line()`), so the key writes its comment, which was right as long
  as that line was not in the log. The same holds, by reading and not driven, where the
  connection in the wait sends nothing (older: there the waiting text's line was written
  before this issue too), and for a line of the pipe that waits with a text of the port
  inside it.
- The pipe's reader (`stdin_repl_read`, a `--pipe` session that keeps a session log) is not
  changed. It reads line by line and never holds a text it has carried out, so no line runs
  twice; but a line that arrives while an earlier line waits is carried out INSIDE that wait,
  before the earlier line has ended (measured with a child xschem: the lines' own order file
  reads `L1-begin L2 L3 L1-end`). That reaches a last line `exit`: fed a line that starts a
  run in the foreground, a line that writes the netlist and a line `exit`, xschem writes the
  netlist while the run is under way and ends there, inside the run's wait. The simulator
  (a stand-in) is ended with it before it has finished, what stands after `simulate` in the
  first line is never carried out, the exit status is 0 and nothing is said. A session with
  a display keeps a session log unless it was started with `--nolog`, so that is what a
  `--pipe` session on a display does. With no session log Tcl's own reader takes the lines,
  and they run in order.
- A text that closes its own socket: nothing is said and nothing is left (row A7; before, a
  background error `can not find channel named "sock..."`, and the connection's three
  entries of the port's array stayed). A text that closes its own socket and then WAITS,
  while a new connection is given the channel name that became free: the reader would write
  its answer to, and close, that other connection (read, not driven).
- `bespice_getdata` (the connection of the BeSpice waveform viewer) keeps the line it read and
  carries nothing out: no text can run twice there. `src/gtkwave_server.tcl` is a file for
  gtkwave's own Tcl, not read by xschem; its reader takes a new line at every turn and so
  does not repeat one (read, not driven).
- A second connection's text is carried out in whatever state the first one's wait left, in
  the middle of that wait (older; issue 2376's second open point is the wider question).

## Open

1. **The pipe's order** (the pipe's limit above): a line that arrives while an earlier line
   waits is carried out inside that wait, a last line `exit` included. The other choice: the
   pipe's reader takes no new line until the line it is carrying out has ended; that changes
   what a script sees that feeds a `vwait` from a later line of the same pipe.
2. **The log's flag per text** (the flag's limit above): the pipe's reader and the Command
   window ask the same one flag and do not note it, and a line written by no text counts for
   the text that waits. The choices: the same note in those two readers, or a flag of its own
   for each text under way, kept in C where the lines are written.
3. **The port listens on every interface** where a user sets `xschem_listen_port` (no
   `-myaddr`; issues 0004 and 0519 hold the choices). Not touched here.
4. **The mark of a fresh start, beside the flag** (the limit of a copy in hand above): a text
   that begins inside another text's wait ends the wait for the line of the start that the
   waiting text made. The cure would note the window's mark of a fresh start
   (`xctx->hand_start_fresh`, in C) where the flag is noted, and put it back with it; it is
   not in `xschem_getdata` alone, and it has to keep the rows of issues 2117, 2303 and 2327.

## Rows

`tests/headless/test_port_message_runs_once_2387.tcl`, every arm; the clients of the A, B1,
B3, B4, S, P and T rows are a second process (`tclsh`, the suite's own client script), told by a
file when to close:

- A1 the client closes while its text waits; A2 it closes its sending side and reads the
  answer; A4 the same with a text that waits in a loop on `update`; A3 its socket is already
  reset when the answer is written.
- A5 a second text on the same connection while the first waits; A6 the event loop is run
  between the text's return and the close (a write trace on the port's array that calls
  `update` when the answer is stored), the client having closed its sending side; A7 a text
  that closes its own socket.
- S1 the text waits for a simulator run in the foreground (a stand-in: a shell script that
  ends when the suite lets it) and the client closes its sending side meanwhile: one run, and
  the answer after it.
- B1 a text that does not wait; B2 two clients at once, the second served while the first
  waits; B3 a client that sends and waits for the answer; B4 a client that closes its sending
  side at once and reads.
- P1 issue 2376's rule after the wait of a client that closed its sending side.
- T1 the limit of a message in two pieces.
- With a session log: L1 the lines of a text that succeeded and of one that failed; L2 a
  control (the log held the text of B4 once also where the text was carried out again and
  again). The flag: L3 and L6 controls (nothing else in the wait; the client reads, the
  client has closed), L4 another connection's text in the wait, L5 the same with the waiting
  text's client gone, L7 a text whose own command wrote its line. L8 the lines the log
  gained from L4's shape, given again in a child xschem: each text acts once. L9 three
  texts, each carried out in the wait of the one before: each one's own line once, in the
  order in which they ended.

`tests/headless/test_stdin_tcp_log.tcl` (the session log's lines of the pipe and of the port)
is registered with it, in both lists: its two child rows run on every arm, its rows of the
port where this session keeps a session log.

## Related

- Issue 0519, "When the wedge fires", point 1, measured the same entry of the reader in
  August, with the loss of `puts` as its harm (cured by issue 2267), and names this cure as
  the first part of its candidate V3. Its other parts are not touched here.
- Issue 2376: the rule for a client's switch that does not arrive; its suite's rows K2, K6
  and C5 need a second message to be taken in while the first one waits, and hold.
