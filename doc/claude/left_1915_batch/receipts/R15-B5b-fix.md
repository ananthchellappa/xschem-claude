# R15-B5b: a client's switch to a window that does not arrive is an error (issue 2376)

Base `5b01cb08e`; on top of the three commits of issue 2375. C and Tcl.

**C function added** (`src/scheduler.c`): `switch_refused()`.
**C code changed**: the `new_schematic` branch and the `switch` branch of `scheduler()` (the
word `-strict` taken off the end of the call; `switch_refused()` asked after a `switch` that
answered other than 0; the two reference comments).
**Procs added** (`src/xschem.tcl`): `client_text_in`, `client_text_out`, `switch_refused`.
**Procs changed**: `xschem_getdata`, `stdin_repl_read` (one call of `client_text_in` before
the evaluation and one of `client_text_out` after it).
**Other files**: `src/xschemrc` (the section of `xschem_listen_port`),
`doc/xschem_man/developer_info.html` (the two commands), `src/startup_quiz_bank.tcl` (one
new question; the explanation of `switch-with-no-name-refuses` corrected).

## What a client saw and why

`xschem new_schematic switch <window>` and `xschem switch <window>` answer 1 when the switch
was not made and 0 when it was, and raise nothing. `switch_window()` and `switch_tab()`
(`src/xinit.c`) refuse while the current window's busy count is up (a simulator waited for
in the foreground, a form of a command) and for a name no tab or window has. A program that
sent ONE message to the command port (`xschem_getdata` evaluates it whole at the top
level): switch to the second window, netlist under a name of its own, name the sheet, while
the first window waited for its simulator, was answered `sheetA.sch`, and the file it had
asked for as the second sheet's netlist held the first sheet's resistor. The pipe's reader
(`stdin_repl_read`) evaluates a line the same way.

## What changed

1. The two doors hand the text they are about to evaluate to `client_text_in` and call
   `client_text_out` after it. The texts under way are a list (`::client_text`), the innermost
   last: a second message that arrives while the first one waits is evaluated inside that
   wait and ends before the first goes on.
2. After a `switch` that answered other than 0 the engine calls `switch_refused()`. Where the
   window asked is the current one (by its name or by its sheet's) nothing more happens.
   Else it names the first test the switch failed (`busy`, `previous`, `none`, `gone`) and
   asks the proc `switch_refused` at the level of the call.
3. The proc answers the sentence to raise, or nothing. It raises for a call that ended with
   `-strict`, and for a call that is a client's text, which is all three of: a message is
   under way; the call is made at the top level (`info level`); the command the call stands
   in (`info frame`) is a piece of the innermost message's text. The third test is what
   leaves a timer's script, a binding and a file being read their old answer while a message
   waits.
4. The engine raises only where the proc answered a sentence. A proc that is not there or
   fails leaves the answer every caller had.
5. `-strict` is read as the last word of a `switch` call after the window's name, and taken
   off before anything else reads the call, so the file and the `draw` or `sheet` word keep
   their places and the replay's tests read the line they always read.

## The sentences, and where each is seen

Each is compared whole, as text, by the rows named; the rows are green on the product and
red on the tree before it.

| sentence | seen where | rows |
|---|---|---|
| `xschem new_schematic switch .x1.drw: the switch was not made, because a command is under way in the current window (.drw, 'sheetA.sch'). Ask again when that command has ended.` | the answer on the command port's socket, while the first window waits for a stand-in simulator; the same for `.x2.drw`, a window of its own | P1B, P1C |
| `xschem switch .x1.drw: the switch was not made, because a command is under way ...` | the same socket, the short form | P4 |
| `xschem new_schematic switch .x9.drw: the switch was not made, because no tab or window of that name is open. xschem windows lists the tabs and windows there are.` | the socket (P5, P6, P9, K2); the result of a `catch` in a script with `-strict` (S2, S5); the standard error of a child xschem that read the line from its pipe (C2) | P5, P5b, P6, P9, K2, S2, S5, C2 |
| `xschem new_schematic switch previous: the switch was not made, because there is no previous tab to go to. xschem windows lists the tabs and windows there are.` | a script with `-strict`, the windows interface set for that one call | S6 |
| `... because the window of that name is not there any more. xschem windows lists the tabs and windows there are.` | NOT driven: read in the proc. It needs a window whose Tk path went away while its place in the engine's table stayed; a probe for it is in the records folder and was not started (it destroys a window behind the engine's back) | none |

The cure the sentences name is followed by row P7: `xschem windows`, sent to the port,
answers a list that holds the main window and the second one by their names, and a switch
to the second one alone then answers 0.

## Rows

`tests/headless/test_client_switch_that_does_not_arrive_2376.tcl`, registered in both lists
of `tests/run_regression.tcl`. BEFORE is a copy of the tree at `5b01cb08e`, the suite's
last text run there through that tree's own `gated_xschem.sh`.

| row | what it holds | BEFORE |
|---|---|---|
| P0 | the fixture: two sheets, each in a tab or window of its own, the port open on a port the system gave | green (control) |
| P1B, P1C | the first window waits for its simulator; ONE message: switch to the tab (B) or to the window of its own (C), netlist under a name of the client's, name the sheet: the answer is the sentence, no file under that name, the first window still current | red: `{{0 1 {}} sheetA.sch RA .drw}`, the answer names the first sheet and the file asked for holds the first sheet's resistor |
| P2B, P2C | in the same wait a message with no switch is carried out on the current window | green (control) |
| P3B, P3C | the same message once the window is free: the switch is made, the file holds the second sheet's resistor | green (control) |
| P4 | the short form in the same wait | red |
| P5, P5b | a window that is not there, both forms: the sentence, no file, nothing after the switch | red |
| P6 | the next message after an errored one is carried out; a message that catches the error goes on | red |
| P7 | `xschem windows` on the port; a switch that arrives answers 0 | green (control) |
| P8 | a switch to the current window while it waits raises nothing and the message goes on | green (control) |
| P9 | a refused switch before a save: the sheet stays unsaved, the files keep their bytes, nothing is written beside them | red |
| S1 | a script without the word: 1, nothing raised, both forms | green (control) |
| S2 | `-strict` last, both forms, also after the file and the draw word | red |
| S3 | the current window busy: 1 without the word, the sentence with it; the current window by its name and by its sheet's raises nothing with the word | red |
| S4 | with the word a switch that arrives answers 0 and is made | green (control) |
| S5 | the word inside a proc | red |
| S6 | `previous` with no previous tab | red |
| K1 | a message waits by itself; a proc's switch, a timer's script at the top level, and again after a second message came and went: all answer 1 | green (control) |
| K2 | a second message inside the first one's wait gets the error; the first goes on and its own switch after the wait gets it too | red |
| K3 | a proc the message calls and a file it reads keep the answer | green (control) |
| K4 | after an errored message (the switch's error, and an error of the message's own) the same command in a script answers 1 | red |
| C1 | `stdin_repl_read` fed a line from a channel: the line ends at the switch, for a window that is not there and for a busy current window; the reader raises nothing; the next line runs | red |
| C2 | a child xschem (`--pipe`, a session log) reads four lines from its pipe: no file, the sentence on its standard error, the caught sentence, the next line carried out | red |
| C3 | the child's session log holds the errored line as a comment, no live line of it | red |
| C4 | a child with `--nolog`: the line goes on and the file is written (the limit, pinned) | green (control) |
| L1 (`--logdir`) | a message with no switch writes its line into the session log | green (control) |
| L2 (`--logdir`) | an errored message's lines are comments, none live; a script's refused `-strict` switch writes no line | red |

BEFORE, whole, with the first commit's text of the suite (it held one row more, for a reader
of sockets that xschem never uses; that row went with the second commit): `--nogui` and
display `RESULT: 17 FAILED (12 passed)` each, `--logdir` `RESULT: 18 FAILED (13 passed)`; the
red rows are the same on the three arms (and L2 with the log). The product's new Tcl with
the binary of before the build: the same 17 red.

## Mutants (through `gated_xschem.sh`; each an exact swap both ways, taken out again, `git diff --stat` read after)

| mutant | red rows |
|---|---|
| 1: the port's door does not mark its message | P1B P1C P4 P5 P5b P6 P9 K2 K4 (`--nogui`); and L2 with `--logdir` |
| 2: the pipe's reader does not mark its line | C1 C2 C3 |
| 4: the error dropped (the proc answers nothing) | every row that is red on BEFORE: 17 on `--nogui`, 18 with `--logdir` |
| 5: the port's door clears its mark only after a message that did not fail | S1 K4 |
| 6: the test "the call stands in the message's text" dropped | K1 K3 |
| 7: the test "the call is made at the top level" dropped | K1 |
| 8 (C, built): the test "the window asked is the current one" dropped | P8 S3; taken out, built again (`make -q` 0), the suite `ALL PASS` before anything else |

In the first commit the clear of the mark after an error was mutated in the port's door
only. The second commit's rows hold it for the pipe's reader too (row C5, below).

## Runs of the suite on this copy

`make -C src` (serial, behind the guard): rc 0, no warning; `make -q -C src`: 0.

| arm (each through `tests/headless/run_suites.sh`, a private display) | verdict line |
|---|---|
| `--nogui` | `PASS     | test_client_switch_that_does_not_arrive_2376 run 1/1  RESULT: ALL PASS (29 checks)` and one `skip:` line (L1, L2: no session log) |
| display | `PASS     | test_client_switch_that_does_not_arrive_2376 run 1/1  RESULT: ALL PASS (29 checks)` and the same `skip:` line; `create` made a tab (`.x1.drw`), `create_window` a window of its own (`.x2.drw`) |
| `--logdir` | `PASS     | test_client_switch_that_does_not_arrive_2376 run 1/1  RESULT: ALL PASS (31 checks)`, no `skip:` line |

A `test home` that had been used: `XSCHEM_TEST_HOME` set to a folder in which the suites of
issues 2375 (display), 2371 (`--logdir`) and 2174 (display) had just run and which held the
`.xschem/geometry` the last of them left: display `ALL PASS (29 checks)`, `--logdir`
`ALL PASS (31 checks)`, and `--nogui` `ALL PASS (29 checks)` in the same folder before the
last of the three had run.
`git status --short` after the runs shows the item's own files only.

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. The batch's
list check: both lists end with `headless/test_no_untitled_litter`, no entry twice, no stray
entry, the quiz bank complete.

## Families and fences

Each suite alone, one start at a time, through `run_suites.sh`, 23 December 2026, 09:08 to
09:19. A cell is the suite's own count; `skip` counts its `skip:` lines. **The table is not
whole**: at 09:18:20 a whole regression of another copy began and no start of this item was
made after it. `not run` is that.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_execute_tcl_dialog_one_press_at_a_time_2267` | ok (1 checks), 1 skip | ok (33 checks), 1 skip | ok (34 checks) |
| `test_failed_command_is_a_comment_as_a_whole_2371` | ok (11 checks), 1 skip | ok (27 checks) | ok (27 checks) |
| `test_already_open_question_1954` | ok (10 checks), 6 skip | ok (49 checks) | ok (49 checks) |
| `test_block_beside_bench_question_1961` | ok (3 checks), 6 skip | ok (17 checks), 1 skip | ok (17 checks), 1 skip |
| `test_switch_with_no_name_refuses_2314` | ok (5 checks), 1 skip | ok (6 checks) | ok (6 checks) |
| `test_stdin_tcp_log` | not run | not run | ok |
| `test_startup_quiz` | ok (856 checks) | not run | not run |
| `test_selflog_grep_guard` | ok (394 checks) | not run | not run |
| `test_home_isolation` | ok (123 checks) | not run | not run |
| `test_issue_stamp` | ok (102 checks) | not run | not run |
| `test_registered_banner_1626` | ok (10 checks) | not run | not run |
| `test_ase_saved_results_1705` | ok (85 checks) | not run | not run |
| `test_no_untitled_litter` | ok (30 checks), 2 skip | not run | not run |
| `test_log_lines_replay_as_the_session_went_2232` | ok (9 checks), 8 skip | ok (8 checks), 9 skip | not run |
| `test_a_replay_goes_on_where_its_session_went_on_2358` | ok (3 checks), 1 skip | ok (84 checks) | not run |
| `test_a_replay_goes_on_at_a_window_whose_name_is_shifted_2363` | ok (13 checks), 1 skip | `TIMEOUT` at 200 s (below) | not run |
| `test_tab_bar_doors_write_their_lines_2292` | ok (0 checks), 2 skip | not run | not run |
| `test_tab_line_that_makes_none_stops_replay_2252` | ok (12 checks), 2 skip | not run | not run |
| `test_window_line_at_change_of_front_2313` | ok (0 checks), 2 skip | not run | not run |
| `test_toolbar_own_window_2375` | ok (2 checks), 1 skip | ok (28 checks), 1 skip (09:07, in the used test home) | not run |

`test_a_replay_goes_on_at_a_window_whose_name_is_shifted_2363` on the display arm ended at
the runner's 200 s (`TIMEOUT`, no row read), its last 40 s beside the opening of that whole
regression; the suite before it took 145 s on the same arm. The same suite ran into the same
bound under load before this item (an earlier reading of this batch measured it green with
`SUITE_TIMEOUT=900`, in 334 s; the second reading of this item: green with
`SUITE_TIMEOUT=600`, in about 340 s on either arm). It was not started again in that pass. It sends nothing through a door of
this item: its second xschem reads a `--script` file with its pipe at `/dev/null`.

The nearest five name `xschem_getdata`, `setup_tcp_xschem` or `stdin_repl_read`, or hold the
old answer of a switch by name; the next seven are the replay's and the tab bar's suites,
whose lines are the switch's two forms; `test_stdin_tcp_log` is not registered and needs the
session log. What was NOT run in that pass: the other registered suites that hold a switch
by name in their own text or name a changed proc (236 by a search of the two lists at that
commit; none of them sends text through the port or the pipe), 11 suites of the same kind
that are in no list, and the whole regression.

## Join

- `tests/run_regression.tcl`: one entry in each list, before
  `"headless/test_no_untitled_litter"]`.
- `src/startup_quiz_bank.tcl`: one question after the one of issue 2375
  (`switch-strict-word-for-a-script`), topic `Scripts`; one explanation corrected
  (`switch-with-no-name-refuses`).
- `doc/claude/issues/NUMBERING.md`: 2376 taken, the pointer at 2377.
- `doc/claude/TEST_LESSONS.md`: one subsection of its own after the one of issue 2371 and
  before the one of issue 2372.
- `src/xschem.tcl`: the three procs stand after `script_text_out`; one line before and one
  after the evaluation in `xschem_getdata` and in `stdin_repl_read`.

## Decisions that are the user's

1. The word and its place: `-strict`, last in the call.
2. A switch to the window that is current raises nothing, also while that window is busy:
   the message goes on in the busy window, as before.
3. A `--pipe` session with no session log is not covered: its lines are read by Tcl's own
   reader. Row C4 pins what happens there.
4. A proc a client defines and a file it reads need the word; only what is written in the
   message at its top level gets the error by itself.

## Met beside the item

- `create_window` with no display writes `can't read "toolbar_visible": no such variable`
  on standard error once, on both trees. Not touched.
- BEFORE's session log, for a message whose switch was not made and none of whose commands
  wrote a line of its own, holds the message's text live, the switch among it. For a client's
  message that is repaired here (the lines are comments); for a script without the word it
  is as it was.
- `xschem_getdata` evaluates what has arrived when it reads, answers and closes: of a
  message that comes in two pieces the first is carried out and the second is not (measured
  at the second reading). As it was.
- A message with no switch is carried out in the middle of another window's wait, on
  whatever window is current. Not asked for here; the issue file's second open point.
- `tests/headless/test_stdin_tcp_log.tcl` is in no list of the regression.

## What is left

- The sentence of a name that is known while its window is gone is read, not driven.
- No row sends a client's message from a second PROCESS to the port: the client is a socket
  of the suite's own process, served by the same event loop. The pipe is driven by a child.
- The family's display and `--logdir` arms are not whole (the table above), and the suite of
  issue 2363 on the display arm ended at the runner's time bound and was not started again.
- The clear of the mark after an error has a row and a mutant for the command port only.
- The other suites that hold a switch by name were not run, nor the whole regression.

## After the second reading: the rule reads Tcl's frames; a tab with the tabs setting off; the word in a wrong place (the second commit)

The first commit was put onto the landed head `32c52cc0f` (a rebase; no conflict), built, and
its suite run once on the three arms (29, 29 and 31 checks, green). Everything here is on
top of it.

### What the second reading found, and what was measured first

The rule's third test (the command the call stands in is a piece of the message's text)
struck in the program's own code: the main window's close script of the windows interface
holds `xschem new_schematic switch .drw`, the most likely text of a client's switch to the
main window, and it is a top-level script. Run while a message with those words waited and
another window was busy, it raised in its middle (Tk's error box, the close question not
reached, the busy window left with the main window's settings). The same test left a
message that puts off its own switch (`after idle {...}`) and waits for it with no answer.

Measured before anything was built (a probe in the process, the rule's procs replaced there
only; Tcl 8.6.17; the command port with a real socket and the pipe's reader on a file event;
a display and none, the same lines on both): for every frame under way `info frame` gives
the command that frame is at. `client_text_in` notes the number of the frame right above
its door. The message's own frame is the first frame there on the pipe and the second on
the port (the port's `catch` has one between). `depth` below is how many frames the call's
frame stands above the message's.

| the switch stands | depth | first commit | now |
|---|---|---|---|
| on a plain line; after `;`; in the test or body of `if`; in `while`; in `expr {[...]}`; in a bracket; with the name in a variable; in the body of Tcl's `switch` | 0 | the sentence | the sentence |
| in the body of `catch`, `foreach`, `eval {...}`, `eval "..."`, `eval [list ...]`, `uplevel #0 {...}`, `time`, `try` | 1 | the sentence | the sentence |
| the same, and in the body of `if`, `while`, Tcl's `switch`, with the switch on a CONTINUED line (a backslash at the line's end); continued at the top level it always raised | 1 | 1: not raised (the closing read's first finding) | the sentence, since the last pass (below) |
| in `eval {if {1} {...}}`; in `eval {eval {...}}` | 1; 2 | the sentence | the sentence |
| in a text the message builds, then `eval $t` | 1 | 1 | 1 |
| in a proc the message defines and calls; in `namespace eval`; in `apply` (each at level 2) | 1 | 1 | 1 |
| in a file the message sources | 1 | 1 | 1 |
| in a proc of the message that does `uplevel #0 {...}`; in a body handed to a proc of the message; in a file whose line is letter for letter in the message | 2; 2; 1 | the sentence | **1** |
| in a timer's or an idle script the message set, run in its `vwait`; in an idle script run by its `update`; the same inside `eval {...}` or `catch {...}` | 1 or 2 | the sentence, raised in the background; the message waited on | **1**, the message goes on |
| in a timer of the program, a file event, a binding, a file read by a timer, the script `wm protocol` holds (run by a timer), a variable's trace set off by a timer: each with the message's letters, run in its wait | 1 or 2 | the sentence, in the program's own script | **1** |
| in a timer with a command of the FIRST message, run while a second message waits | 1 | 1 | 1 |
| in a second message taken in while the first waits; in a pipe line taken in while a port message waits; in the first message after that | 0 | the sentence | the sentence |
| in a variable's trace whose script is the bare switch, set off by the message's own write (no wait) | 0 | the sentence | the sentence |

In the last line Tcl shows no frame of the message (the write is a compiled instruction), so
the two are not told apart there; the answer is the first commit's. No trace of the program
is written that way. Every line where "now" raises, the first commit raised too: the change
only takes raises away. A real close request of a window manager was not sent in this pass
(the script `wm protocol` holds was run by a timer, at the top level); the closing read
sent one, with a real pointer on the window manager's close button, and the rule held.

### What changed

- `client_text_in` keeps, with each message, the number of the frame right above its door.
  `switch_refused` (`src/xschem.tcl`) raises without the word where a message is under way,
  the call is at level 1, the message's own frame is found (the first or the second above
  the door, the lower one whose command is a piece of the message) and every frame from
  there up to the call's holds a command that is written in the command of the frame below
  it. The test of the text against the whole message is gone.
- `switch_refused()` (`src/scheduler.c`) names one reason more: the name is a tab while the
  tabbed interface is turned off (`tab`), told with a sentence of its own.
- `strict_word_misplaced()` (`src/scheduler.c`, new), asked by both branches after the word
  was taken off the end: the exact word in any other place is an error for every caller.
  `xschem switch -strict` and `xschem new_schematic switch -strict` alone are that error too:
  a call with no name is an error already (issue 2314), and no tab or window is named so.
- `src/gtkwave_server.tcl` is as before the item (xschem never reads it); its row and its
  mutants went.
- Words: the two reference comments, `doc/xschem_man/developer_info.html`, `src/xschemrc`
  ("as a command of the message, at its top level"; "a session that keeps a session log";
  the word in a wrong place), the issue file (what counts as the message's own; what runs
  while it waits; the session-log paragraph; two rows of the table; the limits).

### Rows added or changed (the suite: 38 checks with no display, 40 with one, 42 with a session log)

| row | what it holds | the first commit's rule in this suite | BEFORE |
|---|---|---|---|
| F1 (display) | the main window's close script of the windows interface, taken from `setup_tabbed_interface`, run while a message with the same switch text waits and another window is current and busy: no error box, the close question reached, each window keeps its own setting, the message's own switch after its wait is made | red | green: as before the item |
| X1 | a message that puts off its own switch and waits for it: the reply and the next line as they always were | red | green: as before the item |
| K5 | a timer's script with, letter for letter, a command of the waiting message: 1 | red | green |
| K6 | a timer's script with a command of the first message, run while a second message waits: 1 | green (the reader's mutant 14 was the red) | green |
| K7 | a proc of the message that evaluates a body at the top level, a body handed to such a proc, a file whose line is in the message: 1 | red | green |
| K2 (changed) | the second message has a window name of its own and waits itself | green | red |
| K3 (wider) | also `namespace eval`, `apply`, a built text: 1 | green | green |
| P10 | a switch in the test of `if`, in `foreach`, `eval {...}`, `uplevel #0 {...}`, `eval {if ...}`: the sentence | green | red |
| C5 | a pipe line that failed, taken in while a port message waits: the port message's own switch after the wait still gets the error | green | red |
| S7 | a name that is not there, asked while the window is busy: the busy sentence; asked again when free: the other | green | red |
| T1 (display) | a tab asked for with the tabbed interface off: the new sentence with the word and in a message; 1 without the word; made with the interface on | red (C: the reason) | red |
| W1 | the word in a wrong place, eight calls in both forms: the error that says where it goes, nothing switched | red (C) | red |
| W2 | `-STRICT`, `--strict`, an empty name with the word, `./-strict`: as they were | green | red in its last call only (the word after `./-strict`) |
| R1 | the rule's proc renamed away, and replaced by one that fails: 1, a message goes on; put back: the word raises | green | red in its last call only (the word) |

"The first commit's rule in this suite" is mutant `old` below (the first commit's test put
back into the proc) for the Tcl rows, and the mutants of the C lines for T1 and W1.

### Mutants (each an exact swap both ways in the tree's text, the suite on the display arm through `gated_xschem.sh`, taken out, `MUTANT` searched for after; the C ones built in and built out, `make -q` 0 and the suite green at the end)

| mutant | red rows |
|---|---|
| `old`: the first commit's text test in place of the frames | K5 K7 X1 F1 |
| 1: the port's door does not mark | P1B P1C P4 P5 P5b P6 P9 P10 T1 K2 K4 C5 |
| 2: the pipe's reader does not mark | C1 C5 C2 C3 |
| 4: the error dropped | 22 rows: every row that reads a sentence |
| 5: the port's door clears its mark only after a message that did not fail | K2 |
| 9: the pipe's reader clears its mark only after a line that did not fail | C5 |
| 6n: what stands in a frame above the message's is not asked | K1 K5 K6 K3 K7 X1 F1 |
| 16: a frame's command need not be written in the one below | K1 K5 K6 K3 K7 X1 F1 |
| 7n: the level test dropped | K3 |
| 13: `client_text_out` takes the outermost message off | K2 C5 |
| 14n: the rule reads the outermost message | K2 C5 |
| 15: only the message's own frame counts (no body above it) | P6 P10 T1 C2 |
| c8 (C): the test "the window asked is the current one" dropped | P8 S3 |
| ctab (C): the reason `tab` not named | T1 |
| cword (C): the word's place not asked in `xschem new_schematic switch` | W1 |
| cword2 (C): the same in `xschem switch` | W1 |
| cbusy (C): a name that is not there told before the busy window | S7 |
| cnum (C): the number not set again after the rule answered nothing | S1 K1 R1 |

The second reader's own mutants (its file, procs redefined in the process, the suite's last
text, no display):

| the reader's mutant | red rows |
|---|---|
| 4: the error dropped | 19 rows on this arm: every row that reads a sentence |
| 5: the port's door clears its mark only after a message that did not fail | K2 |
| 6: the first commit's text test dropped | does not apply: that test is gone (the file says so and stops); the new test's own mutants are 6n and 16 above |
| 7: the level test dropped | K3 |
| 9: the pipe's reader clears its mark only after a line that did not fail | C5 |
| 13: `client_text_out` takes the outermost message off | K2 C5 |
| 14: every message under way is read, not the innermost | K2 C5 |

### Runs

All on 23 December 2026, each start behind the batch's guard, one at a time, a private
display. A whole regression of another copy held every start from 12:42 to 14:59; the runs
below were made after it, on the commit's own text.

| what | result |
|---|---|
| `make -C src` (serial), `make -q -C src` | rc 0, no warning; 0 |
| the suite through `tests/headless/run_suites.sh`, three times running on each arm | `--nogui` `ALL PASS (38 checks)` three times (three `skip:` lines: T1, F1, L1 and L2); display `ALL PASS (40 checks)` three times (one `skip:` line: L1 and L2); `--logdir` `ALL PASS (42 checks)` three times, no `skip:` line |
| the same after the C mutants were built out again | 38, 40, 42: green |
| a used test home (the suites of issues 2375 and 2174 had just run in it on the display arm; it held the `.xschem/geometry` they left) | display 40, `--logdir` 42, `--nogui` 38: green |
| the suite's text on the tree before the item (`5b01cb08e`, through that tree's `gated_xschem.sh`) | `--nogui` `22 FAILED (16 passed)`; display `23 FAILED (17 passed)`; `--logdir` `24 FAILED (18 passed)`. Red: P1B P1C P4 P5 P5b P6 P9 P10 S2 S3 S5 S6 S7 W1 W2 K2 K4 C1 C5 C2 C3 R1, and T1 with a display, L2 with the log. Green there: P0 P2B P3B P2C P3C P7 P8 S1 S4 K1 K5 K6 K3 K7 C4 X1, F1 with a display, L1 with the log |
| `tclsh tests/headless/issue_stamp.tcl`; the batch's list check; the quiz bank | `ISSUE-STAMP: ok (0 problems)`; both lists end with `headless/test_no_untitled_litter`, no entry twice, no stray entry; the bank parses |
| `test_issue_stamp`, `test_home_isolation`, `test_startup_quiz` (`--nogui`) | 102, 123, 856 checks: green |
| `test_execute_tcl_dialog_one_press_at_a_time_2267` | `--nogui` 1 (1 skip), display 33 (1 skip), `--logdir` 34: green |
| `test_failed_command_is_a_comment_as_a_whole_2371` | 11 (1 skip), 27, 27: green |
| `test_already_open_question_1954` | 10 (6 skip), 49, 49: green |
| `test_block_beside_bench_question_1961` | 3 (6 skip), 17 (1 skip), 17 (1 skip): green |
| `test_switch_with_no_name_refuses_2314` | 5 (1 skip), 6, 6: green |
| the replay's suites, `--logdir`: 2232, 2252, 2292, 2313, 2358 | 62 (1 skip), 38, 49, 74, 84 checks: green |
| `test_a_replay_goes_on_at_a_window_whose_name_is_shifted_2363`, `--logdir`, `SUITE_TIMEOUT=600` | 70 checks, green, in about 350 s |

### Not done, not run

- A real close request of a window manager was not sent in this pass: row F1 runs the close
  script from a timer, at the top level. (The closing read drove it with a real pointer.)
- The sentence of a name that is known while its window is gone is still read, not driven.
- Tcl 8.5 was not measured (this machine has 8.6.17).
- No client in a second process in a row (the second reading drove one by hand).
- `test_selflog_grep_guard`, `test_registered_banner_1626`, `test_ase_saved_results_1705`,
  `test_no_untitled_litter` and `test_toolbar_own_window_2375` on `--logdir` were not run in
  this pass (the second reading ran them green on the first commit); the replay's suites
  were run on `--logdir` only; the other suites that hold a switch by name, and the whole
  regression, were not run.

## After the closing read: a continued line inside a body, the tab sentence's cure, the word before the sub-word (the third commit)

On top of the second commit, one commit more. What the closing read found and what was done:

- **A switch on a continued line inside a body was not raised** (both commits). Tcl reads a
  backslash at a line's end, the line end and the blanks after it as ONE blank where it reads
  a braced word. The body's frame therefore holds `xschem new_schematic switch  $w` (two
  blanks) while the frame below still holds the two lines, and "written in" failed: the
  chain ended, the answer was 1, the message went on in the window that stayed current.
  `switch_refused` (`src/xschem.tcl`) brings both sides of each comparison to that one blank
  (`regsub` of a backslash, a line end and the blanks after it). Measured first on the tree
  as it was, with the closing read's own probes (a client in a second process): the seven
  shapes of its list on the port and the two on the pipe answered 1 and went on; after the
  change each raises (in `catch` the sentence is in the variable), and the three forms of
  the fault itself (window A busy, the message switches on a continued line and netlists)
  answer the sentence and write no file. No other record of those probes moved.
- **The frames table of the pass before is unchanged.** The probe of that pass was run again
  on both arms in a second form whose column is the product's own rule as it stands (its
  lines taken out of the proc by `info body` and run in the probe's proc): the two tables are the
  tables of the pass before line for line but for one word in the probe's own last frame of
  each record (its proc is now made from a text, so Tcl names that frame `proc` where it
  said `source`); with that word mapped, `diff` prints no line on either arm, and the counts
  of raised and not raised records are the same (46 and 43 with a display, 46 and 40 with
  none).
- **What the change newly raises**: where the message's own WAITING command holds the script
  the event loop then runs, and the switch in that script stands on a continued line. That
  constructed shape was raised already with the switch on one line (the limit in the issue
  file); with a continued line it answered 1 and is now raised too. A timer of the program
  whose text is a command of the waiting message but for the message's continued line
  answers 1 as before (row K8): it is not written in the command that waits.
- **The tab sentence names the variable.** The menu entry View > Tabbed interface is grey as
  long as a tab or a second window is open, so the first half of the cure could not be
  followed. The sentence ends: "Turn it on again (set tabbed_interface 1) and ask again, or
  name a window. xschem windows lists the tabs and windows there are." Row T1 takes the
  command out of the sentence and carries it out as written.
- **The word before the sub-word** (`xschem new_schematic -strict switch <window>`) answered
  2 with nothing said, on the tree before the item too. One test at the head of the
  `new_schematic` branch hands it to `strict_word_misplaced()`: the same sentence.
- **Rows**: P11 (port) and C6 (pipe): the switch on a continued line in the body of `if`, of
  `foreach`, of `catch`, in a body inside another, on one line (control), continued at the
  top level. P12: a message with a lone brace in a comment line (the port's own command then
  holds the message in another spelling, and the message's frame is found by its text). K8:
  above. W1: one case more. T1: the new words and the cure.
- **Papers**: the issue file (the message's own switch may stand on a continued line; the
  word before the sub-word; the limits: a waiting command that holds the script, the trace
  needs a script that ends in a comment sign, a plain `apply` against `apply {{} {uplevel #0
  {...}}}` and `lsort -command {...}`; the close button is said to be driven);
  `doc/claude/TEST_LESSONS.md` (the first rule's bullet out, a lesson on a body's frame in);
  the table above (one row for the continued line). `src/xschemrc` and
  `doc/xschem_man/developer_info.html` hold no sentence that stopped being true and are not
  changed. The tip of the day is not changed.

### Mutants of this pass (the suite on the display arm)

| mutant | what it is | red rows |
|---|---|---|
| `17` | the bringing-to-one-blank taken out (the rule of the commit before) | P11 C6 |
| `18` | the message's text taken out of the rule's first step: the frame right above the door is the message's own, whatever it holds | P11 P12 K8 |
| `19` | the tab sentence names a wrong cure | T1 |
| `cpre` (C, built) | the word before the sub-word is not asked | W1 |
| `old` | the first commit's rule put back | P11 K5 K7 C6 X1 F1 |
| `1` | the port's door does not mark its message | P1B P1C P4 P5 P5b P6 P9 P10 P11 P12 T1 K2 K4 K8 C5 |
| `2` | the pipe's reader does not mark its line | C1 C5 C6 C2 C3 |
| `4` | the error dropped | P1B P1C P4 P5 P5b P6 P9 P10 P11 P12 S2 S3 S5 S6 S7 W2 T1 K2 K4 K8 C1 C5 C6 C2 C3 R1 |
| `5`; `9` | a door clears its mark only after a message that did not fail (the port; the pipe) | K2; C5 |
| `6n`; `16` | the frames above the message's are not asked; a frame's command need not be written in the one below | K1 K5 K6 K3 K7 K8 X1 F1, each |
| `7n` | a call inside a proc's level counts too | K3 |
| `13`; `14n` | the outermost message is taken off; the outermost message is read | K2 C5, each |
| `15` | the call must stand in the message's own frame | P6 P10 P11 T1 C6 C2 |
| `c8`; `ctab`; `cword`; `cword2`; `cbusy`; `cnum` (C, each built) | as in the pass before | P8 S3; T1; W1; W1; S7; S1 K1 R1 |

After the last one the real code was built (`make -C src` rc 0, no warning), `make -q`
answered 0, no `MUTANT` text was left in `src`, and the suite was green on three arms.

### Runs of this pass

Every start behind the guard and then the one-tree lock, one at a time, a private display,
low priority. Times are the runner's `date` at each verdict (23 December 2026).

| what | `--nogui` | display | `--logdir` |
|---|---|---|---|
| the suite, time 1 | 17:08:12 PASS 42 | 17:08:19 PASS 44 | 17:08:26 PASS 46 |
| time 2 | 17:12:09 PASS 42 | 17:12:16 PASS 44 | 17:12:23 PASS 46 |
| time 3 | 17:12:28 PASS 42 | 17:12:35 PASS 44 | 17:12:43 PASS 46 |
| in a used test home (after `test_refusal_line_comes_down_2174`, 17:12:44 PASS 22, had left `.xschem/geometry` and `.cache/openbox/openbox.log`) | 17:13:03 PASS 42 | 17:12:51 PASS 44 | 17:12:58 PASS 46 |
| on the tree before the item (`5b01cb08e`) | 17:13:07 26 FAILED, 16 passed | 17:13:14 27 FAILED, 17 passed | 17:13:21 28 FAILED, 18 passed |
| after the last C mutant, the real code | 17:19:40 PASS 42 | 17:19:47 PASS 44 | 17:19:55 PASS 46 |

Red on the tree before the item: the list of the pass before and the four new rows that ask
for the error (P11, P12, K8, C6); W1's new case answers 2 there.
The five nearest suites on three arms (2267: 1, 33, 34 checks; 2371: 11, 27, 27; 1954: 10, 49,
49; 1961: 3, 17, 17; 2314: 5, 6, 6), `test_issue_stamp` (102), `test_home_isolation` (123),
`test_startup_quiz` (856), `test_selflog_grep_guard` (394) with no display: all PASS, 17:16:24
to 17:18:24. The closing read's probes after the change (17:10:55 to 17:11:27, the long one
17:15:51 and 17:16:22): every record as in its report but for the continued-line shapes
(raised), the tab sentence's words and the word before the sub-word (the sentence).
The compiler: `make -C src` rc 0 and no warning each time (the tree's own flags); asked with
`-Wall -Wextra -std=c89 -pedantic` (syntax only) `src/scheduler.c` gives the same 18 warnings
as before the item and before this pass, text for text.
Not run: the replay family (no replay suite sends a switch on a continued line, the tab
state by a client, or the word, and the change writes no log line); the six older C mutants
and the new one on the other two arms; a whole rebuild; the whole regression.
