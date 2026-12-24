# R15-B5n: a text sent to the command port is carried out once, also when its client closes while the text waits (issue 2387)

Procs changed: `xschem_getdata` (`src/xschem.tcl`). No proc added, no C function changed.
(The commit before this one, `style(c89)`, takes one semicolon out of the `setprop` branch of
`scheduler()` in `src/scheduler.c`; it is not part of this item.)

Base: item b's commit (issue 2376) on the landed head of issue 2375. `xschem_getdata` holds
item b's two calls (`client_text_in`, `client_text_out`); the cure is built around them and
moves neither.

## What a client saw and why

A client sends the command port a text that waits (a `vwait`, an `update`, a run waited for in
the foreground) and closes its socket, or only its sending side, while the text waits. The
port's reader, `xschem_getdata`, kept its file event on the socket while it carried the text
out with `uplevel #0`, and kept the text in `xschem_server_getdata(line,$sock)`. A socket
whose other side has closed is readable, so the event loop inside the wait entered the reader
again for the same connection; `gets` answered "nothing more", and the reader carried the
text it held out again, which waited again, and so on.

Measured on the tree before the batch with this suite (its texts stop waiting at their sixth
run), the same with no display, with a display and with a session log:

| Row | What the client does | Before | Now |
|---|---|---|---|
| A1 | closes while the text waits | 6 runs; 5 background errors `can't read "xschem_server_getdata(line,sock...)": no such element in array` | 1 run, none |
| A2 | closes its sending side, reads | 6 runs; the client's answer `ran 6 ended 1` | 1 run; `ran 1 ended 1` |
| A4 | the same, the text waits in a loop on `update` | 6 runs; the answer `ran 6` | 1 run; `ran 1` |
| A3 | closes; its socket is reset when the answer is written | 6 runs; 6 background errors `error flushing "sock...": broken pipe`; the socket open, three entries left | 1 run, none, the socket closed, no entry |
| B4 | closes its sending side at once, the text waits 300 ms by its own timer | 6 runs; the answer `6` | 1 run; `1` |
| S1 | closes its sending side; the text calls `simulate` and waits for a simulator in the foreground (a stand-in) | 6 runs; the answer `ran 6` | 1 run; `ran 1` |

The simulator's case by a probe of its own (`p_sim.tcl`; the stand-in notes each start in a
file, the client closes its sending side at once, the stand-ins are let go after 1.5 s): on
the tree before the batch the stand-in was started 5 times, the window's busy count read 5 in
the wait, and the client had `ran 6` 4 to 9 ms after it had sent; now one start, busy count 1,
`ran 1` after the run's end.

With a display the background errors are Tk's error box (probe `p_box.tcl`: two boxes
"Error: can't read "xschem_server_getdata(line,sock..." for a text that stops waiting at its
third run; none now); with no display they are lines on standard error.

## What changed

`xschem_getdata`:

- `fileevent $sock readable {}` after the text has been read and before it is carried out.
  The reader answers and closes after one text, so it reads nothing more on that socket.
  Another connection has a socket and a file event of its own and is served inside the wait
  as before.
- The answer's `puts` and `flush` stand in one `catch`, and `close` in another, so that the
  three `unset` lines after them are always reached. Measured in plain `tclsh`
  (`sock_gone.tcl`): after a client's close the first write, the flush and the close raise
  nothing; on a socket that is already reset the flush raises `broken pipe`. Before, that
  error left the socket open and its three entries in the array for the rest of the session.

- The log's flag. Where another text handed in line by line is under way when this one
  begins (`::script_text_depth >= 1`, read before the reader's own `script_text_in`), the
  reader notes what `xschem log_action -emitted` says before its own
  `xschem log_action -reset`, and gives the note to `menu_pick_inside_end` when its own line
  is written (issue 2327's proc: `xschem log_action -nothing` for a flag that was raised,
  `xschem log_action -reset inside` for one that was not, nothing for an empty note).
  The test for "inside another text" is the count the reader itself raises: it sees a text of
  the port, of the pipe and of `--command` around this one, needs no state of its own, and is
  0 for a text that begins from the event loop of a hand's wait, which is left as it was.
  It does not see a line of the Command window or a menu pick around the text.

Nothing else in the proc is touched: the read loop, `redef_puts` and `redef_puts_back`,
`script_text_in` / `script_text_out`, `client_text_in` / `client_text_out`, the lines that
write the text into the session log.

## The session log of a text that waits

"A line was written" is one flag for the program (`actionlog_cmd_logged`; the `log_action`
branch of `scheduler()`). Measured with a session log and no display, each text sent by a
client in a second process, what happens in the wait run from a timer; "runs / the text's own
line in the log":

| Shape | The tree before the batch | With the file event taken off, the flag not noted | Now |
|---|---|---|---|
| the client reads; nothing else in the wait (control) | 1 / 1 | 1 / 1 | 1 / 1 |
| the client reads; another connection's text in the wait | 1 / 0 | 1 / 0 | 1 / 1 |
| the client reads; a line written from a timer in the wait | 1 / 0 | 1 / 0 | 1 / 0 |
| the client closed; another connection's text in the wait | 5 / 1 | 1 / 0 | 1 / 1 |
| the client closed; nothing else (control) | 5 / 1 | 1 / 1 | 1 / 1 |
| the text's first command writes its own line, then the text waits; a connection that sends nothing comes and goes | 1 / the command's line twice, the wait's line once | the same | 1 / the command's line once, the wait's line not |
| the same text, nothing in the wait (control) | not run | once, not | once, not |

(The texts of that measurement stop waiting at their fifth run.) The log of the last column
given again in a fresh xschem (`replay_action_log_run`, rc 0): the two texts that had another
connection's text in their wait act once each, as do the other connection's lines and the
controls; the text of the third line is not in the log and does not act.

Which text is around which, with a session log (the own line of the text that WAITS; the
inner text's line is there in every case):

| The text that waits | carried out in its wait | Without the note | Now |
|---|---|---|---|
| the port's | the port's (another connection) | 0 | 1 |
| the pipe's line | the port's | 0 | 1 |
| the port's | a line of the pipe | 0 | 0 |
| the port's | a line of the Command window | 0 | 0 |
| a line of the Command window | the port's | 0 | 0 |

The last three are limits of the issue file and one open point: the pipe's reader and the
Command window ask the same flag and take no note.

## Rows

`tests/headless/test_port_message_runs_once_2387.tcl`, a suite of its own: its rows need no
session log and run on every arm, where `test_stdin_tcp_log` reads the session log. Registered
in both lists. The clients of the A, S1, B1, B3, B4, P1 and T1 rows are a second process (`tclsh`
with the suite's own client script); a client closes when the suite writes a file for it and
says so with a file of its own.

- **Red before, green now**: A1, A2, A4, A3, S1, B4 (table above), and A5, A6, A7; with a session
  log also L4, L5, L7, L8, and L6 for its runs (its line was there). Seen red by
  running the suite's text from the records folder against the tree before the batch through
  that tree's own `gated_xschem.sh`.
- **A5** a second text on the same connection while the first waits: the first is carried out
  once, the second never, the client reads the first's answer. **A6** a write trace on the
  port's array calls `update` when the answer is stored, the client having closed its sending
  side: one run, the answer of that run, no background error. **A7** a text that closes its
  own socket: no background error, no entry left.
- **The log's flag** (with a session log): L4 another connection's text in the wait, both
  lines once and in the order in which the texts ended; L5 the same with the waiting text's
  client gone; L7 a text whose first command wrote its own line; L8 the lines the log gained
  from L4's shape, given to a child xschem (`replay_action_log_run`): each text acts once.
  L3 and L6 are their controls (nothing else in the wait). L9 three texts on three
  connections, each carried out in the wait of the one before (the third notes that three
  texts are under way): each text's own line once, in the order in which they ended.
- **Controls** (green before and now): F0 the fixture; B1 a text that does not wait; B2 two
  clients at once, the second answered while the first waits; B3 a client that sends and
  waits for the answer; T1 a message in two pieces (the first piece carried out and answered,
  the second not: the limit as it was); L1 the session log's lines of a text that succeeded
  and of one that failed; L2 the text of B4 written once (the log held it once also where
  the text was carried out again and again: the row's name says it is a control); L3, L6.
- **P1** (issue 2376's rule through the cure; a `skip:` line on a tree without that rule): a
  switch to a window that is not there, after the wait, in the text of a client that closed
  its sending side, gets the error's sentence as the answer and the command after it is not
  carried out.
- `skip:` lines: the L rows with no session log; the rows of the second process where no
  `tclsh` is found; everything where the port cannot be opened.

## Mutants (the proc's body changed in the running xschem, `mut.tcl`; a change that does not meet exactly one place ends the run)

| Mutant | Red rows (session log arm) |
|---|---|
| the cure taken out (no `fileevent ... {}`) | A1 A2 A4 A3 A5 A6 S1 B4 P1 L5 L6 |
| the event put back right after it was taken off, before the text is carried out | the same eleven |
| the event put back when the text has come back, before the answer is stored | A6 A7 |
| the event taken off only where the socket has not ended | B4 |
| the event taken off only where the socket has ended | A1 A2 A4 A3 A5 A6 S1 P1 L5 L6 |
| the two `catch` around the answer taken out | A3 A7 |
| the `catch` around the close taken out | A7 |
| the answer not written (only the close) | every row that reads an answer |
| issue 2376's mark not taken off at the text's end | A1 A2 A4 A3 A5 A6 A7 S1 B1 B3 B4 P1 T1 B2 |
| the flag's note taken out | L4 L5 L7 L8 |
| the note taken, never put back | L4 L5 L7 L8 |
| the flag always raised at the end of a text inside another | L4 L5 L8 |
| the flag always cleared at the end of a text inside another | L7 |
| the note taken only where exactly one text is around | L9 (the middle text's line is not written) |
| none (the body read and put back as it is) | none |

## `tests/headless/test_stdin_tcp_log.tcl`, made fit for the lists and registered

- It reads `scratch.tcl` (the deadman, a scratch folder of its own in the place of the fixed
  folder `/tmp/atom6_stdin_tcp_log_work`), starts each of its two children under `timeout`,
  bounds the wait for a reply by 20 s, and ends with `OVERALL: ok (n checks)` and `RESULT:`
  last.
- Its sixteen checks are there by name. Parts 1 and 2 (seven checks: a child with a session
  log of its own) now run on every arm; part 3 (nine checks: the port in this process, read in
  this session's log) runs where the session keeps a session log and prints one `skip:` line
  elsewhere. Before, the whole suite ended with `RESULT: SKIP (no log)` there.
- Registered in both lists: in the list of the arm with no display its seven child checks run
  and the `skip:` line is printed; in the display arm's list (that arm passes `--logdir`) all
  sixteen run. It stays in `full_audit.sh`'s `logdir_tests`.

## Runs

Every start behind the guard and the one-tree lock, one at a time, on a private display, with
the item's temp folder. Counts are the suites' own.

| Suite | no display | display | session log |
|---|---|---|---|
| `test_port_message_runs_once_2387`, three times running | 15, one `skip:` line | 15, one `skip:` line | 24 |
| the same in a used test home, before row L9 was added | | 15 | 23 |
| the same against the tree before the batch | 9 red, 5 green, two `skip:` lines | 9 red, 5 green, two `skip:` lines | 15 red, 8 green, one `skip:` line |
| `test_stdin_tcp_log` | 7, one `skip:` line | 7, one `skip:` line | 16 |
| the same in a used test home | | | 16 |
| `test_client_switch_that_does_not_arrive_2376`, the reader as the base had it | 42 | 44 | 46 |
| the same, now | 42 | 44 | 46 |

The red rows on the tree before the batch are A1, A2, A4, A3, A5, A6, A7, S1 and B4 on every
arm it was run on, and L4 to L9 with a session log; P1 is a `skip:` line there (that tree has
no rule of issue 2376). What the new rows read there: A5 the first text twice, the second
once, the second's answer, one background error; A6 two runs and the second's answer, one
background error; A7 `can not find channel named "sock..."` and three entries left; L4 no
line of the text that waited; L5 and L6 six runs; L7 the command's line twice and the whole
text after it; L8 the text that waited does not act in the child; L9 the innermost text's
line alone (the second's and the first's are not written). The regression's own rule
(`banner_complete` and `banner_died`, `tests/banner_rule.tcl`) was asked of the output of both
suites on the three arms: complete, not died.

## Families and fences

The registered suites that name `xschem_getdata`, each alone on the three arms, green:
`test_client_switch_that_does_not_arrive_2376`, `test_failed_command_is_a_comment_as_a_whole_2371`,
`test_execute_tcl_dialog_one_press_at_a_time_2267`, `test_already_open_question_1954`,
`test_block_beside_bench_question_1961`. Fences on the three arms: `test_startup_quiz`,
`test_selflog_grep_guard`, `test_home_isolation`, `test_issue_stamp`,
`test_registered_banner_1626`, `test_suite_watchdog_1403`, `test_no_untitled_litter`,
`test_ase_simchoice_1395` (the suite sets a stand-in simulator and says so to
`test_sim_registry_isolate`); with no display `test_ase_saved_results_1705`. All green;
nothing of the list was left unrun.

With the log's flag built, once more: the four suites that name `xschem_getdata` beside
this item's two and item b's, and the suites that give a log again
(`test_doors_write_their_line_2359`, `test_actionlog_suppress_gate`,
`test_log_ends_as_session_2241`, `test_failed_command_is_a_comment_as_a_whole_2371`), each on
the session log arm; `test_selflog_grep_guard`, `test_home_isolation`, `test_issue_stamp`,
`test_registered_banner_1626` with no display; `test_stdin_tcp_log` and item b's suite on the
three arms. All green. `test_startup_quiz` was not run again: the bank did not move, and its
question's proof was read against the changed proc (it holds).

Searched before building: `tests/` and `doc/claude/issues` for `xschem_getdata`,
`xschem_server`, `setup_tcp_xschem`, `stdin_repl_read`, `bespice_getdata`, and for the text of
the lines changed (`server closes`, `puts -nonewline $sock`, `flush $sock`, `close $sock`): no
row and no sentence holds the opposite. Issue 0519 (open since August) measured the same
entry of the reader and names this cure as the first part of its candidate V3; its marks say
nothing of a question kept by the user, and `owed.sh show` names neither the port nor 0519.

## The siblings

- `bespice_getdata`: keeps the line it read in `bespice_server_getdata(last)` and carries
  nothing out. No text can run twice. Read, not changed.
- `stdin_repl_read` (the pipe, a session with a session log): measured with a child xschem
  (`pp_pipe.tcl`): three lines, the first waits 400 ms; the lines' own order file reads
  `L1-begin L2 L3 L1-end`, on the tree before the batch and now: a line that arrives while an
  earlier line waits is carried out inside that wait. No line runs twice (each read takes a
  new line). With no session log (Tcl's own reader): `L1-begin L1-end L2 L3`. Not changed; a
  limit and an open point of the issue file.
- `gtkwave_getdata` (`src/gtkwave_server.tcl`): a file for gtkwave's own Tcl, not read by
  xschem. Read, not driven.
- A message in two pieces: row T1 holds the limit as it was.

## Quiz

`port-text-runs-once-when-its-client-closes`, true/false, a false statement, under the new
topic `Command port` (the topic `Scripts` is full). Its proof reads the proc's body for the
file event taken off before the `uplevel #0`.

## Join

- `xschem_getdata` is the only proc changed. Item b's two calls stand between the new
  `fileevent` line (before `redef_puts`) and the answer; a later item that changes the proc
  keeps the order: the read loop, the `fileevent ... {}` line, `redef_puts`, the marks, the
  `uplevel #0`, the marks off, `redef_puts_back`, the log lines, the answer in its `catch`,
  the close in its `catch`, the three `unset`.
- `tests/run_regression.tcl`: two entries in each list, before `test_no_untitled_litter`.
- `doc/claude/issues/NUMBERING.md`: 2387 is recorded ahead of the pointer, which stays at
  2377.

## Decisions that are the user's

1. The answer's write is caught: a client that has gone, and whose socket is reset, gets no
   answer and nothing is said. The other choice: one line on standard error.
2. `test_stdin_tcp_log` now runs its two child rows on every arm (it skipped whole with no
   session log) and stands in both lists.
3. The session log: a text of the port that waited while another text of the port was
   carried out in its wait is in the log once, AFTER that other text: the lines stand in the
   order in which the texts ended, not in the order in which they began. (A log given again
   carries them out one after the other, in that order: where both set the same thing, the
   session ends with the inner text's value and the replay with the waiting text's.)
4. One connection carries one text: a second text sent on the same connection while the
   first waits is never carried out, and nothing is said for it. Before, it was carried out,
   and the first one a second time.

## Met beside the item

- The pipe's order (above): a card of its own.
- The port listens on every interface where a user sets `xschem_listen_port` (issues 0004,
  0519): read, not driven.
- The log's flag where the pipe's reader or the Command window is one of the two texts, and
  a line written in a wait by something that is no text: measured (table above), not changed;
  an open point of the issue file.
- The pipe's order reaches a last line `exit`: a `--pipe` session with a session log that is
  fed a run in the foreground and then `exit` ends inside the run's wait, with status 0 and
  nothing said. Not changed; the issue file's limit and its first open point.
- `test_client_switch_that_does_not_arrive_2376` leaves two folders `xschem_undo_*` in the
  system's temp folder at each run with no display. They are the undo folders of the sheets
  A and B of the suite's own xschem (the one file in each holds that sheet's text), not of
  its two children. An xschem with no display that holds more than one window or tab at its
  end removes the undo folder of the current one only: `xwin_exit()` closes the others only
  with a display. Measured with a probe of three sheets and one edit in each, its folders
  kept in the records: two left, whichever sheet is current at the end; none where the
  script closes what it opened before it ends (`xschem new_schematic destroy_all force`).
  The cause is in the product, and it stays (a question of its own). That suite now closes
  what it opened in its `t_finish`, with that one line, as a commit of its own: its counts
  are as they were on the three arms, and a run with no display leaves no new folder
  (names newer than a stamp file made right before the run).
- A text of the port that takes a copy in hand and then waits, another connection's text in
  that wait, then the key `u`: the log given again ends with the copy in hand, where the
  session gave it up (before this issue the waiting text was not in the log and the replay
  ended on the session's sheet). Found and measured by the closing read of this item (its
  probe, a display with a session log; not driven again here); a limit and the fourth open
  point of the issue file, no code.
- A pick of a menu made in the wait of a text of the port: the pick's line is in the log,
  the text's is not, the same before this issue (the closing read's measurement); named in
  the issue file's limits and in the list of the comment in `xschem_getdata`.

## What is left

- Not driven: a real simulator (row S1's is a stand-in, a shell script); a client on another
  machine; a client that resets its connection by itself (the suite makes the reset by a
  write of the text's own).
- Not driven: a text that closes its own socket and then waits while a new connection is
  given the freed channel name (read only); the pipe's `exit` case and the two shapes of a
  message in pieces were measured with probes, and are not rows.
- The table "which text is around which" has a row only for its first line (L4, and L9 for
  three deep); the others were measured once with a probe. The line of the pipe that waits
  with a text of the port inside it has no row: the suite's fixture has no pipe to feed.
