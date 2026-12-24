# 2376 — A switch to a window that does not arrive is an error for a program that sends xschem a message, and for a script that asks for it

**STAMP:** `v1 claim=fixed tree=5b01cb08e stamped=2026-12-23 fix=taken open=4`

`xschem new_schematic switch <window>` answers 1 when it did NOT switch and 0 when it did,
and raises nothing. A program that drives xschem through the command port sent one message
(switch to the second window, write its netlist, name the sheet) while the first window
waited for its simulator: the file it asked for as the second sheet's netlist held the first
sheet's devices. Now such a switch raises an error with one sentence and the rest of the
message is not carried out. A script gets the same error with the word `-strict`. Every
other caller keeps the answer. Suite:
`tests/headless/test_client_switch_that_does_not_arrive_2376.tcl` (registered, both lists).

## What a client did and saw

Two sheets are open, each in a tab or window of its own (`.drw` shows `sheetA.sch`, `.x1.drw`
shows `sheetB.sch`). In the first one Simulate was pressed with a simulator that runs in the
foreground, so that window waits and is marked busy. A program then sends ONE message to the
command port (`xschem_listen_port`):

    xschem new_schematic switch .x1.drw
    xschem netlist -noalert asked_for_B.spice
    file tail [xschem get schname]

- The answer on the port was `sheetA.sch`, and `asked_for_B.spice` held `RA`, the resistor of
  the FIRST sheet. Nothing was said: the switch answered 1, and the lines after it were
  carried out in the window that had stayed current.
- The same with a name that no tab or window has (`xschem new_schematic switch .x9.drw`): the
  answer 1, and the netlist of the current sheet under the name asked.
- A line sent to a `--pipe` session did the same: the commands after the switch on that line
  were carried out on the sheet that was current.

A busy window is not left on purpose (issues 1963 and 2078): what is typed, pressed or sent
meanwhile must not move the window a waiting command works in. The fault is that the switch
told its caller so only by the number 1, where 0 is the answer of a switch that was made.
Older than the work of December 2026.

## What it does now

- **In a message another program sends, a switch that is not made is an error.** The message
  stops at the switch: nothing after it is carried out, no file is written, and the answer on
  the port is the error's sentence:
  - a command is under way in the current window:
    `xschem new_schematic switch .x1.drw: the switch was not made, because a command is under way in the current window (.drw, 'sheetA.sch'). Ask again when that command has ended.`
  - no tab or window of that name:
    `xschem new_schematic switch .x9.drw: the switch was not made, because no tab or window of that name is open. xschem windows lists the tabs and windows there are.`
  - `previous` where the windows are no tabs:
    `xschem new_schematic switch previous: the switch was not made, because there is no previous tab to go to. xschem windows lists the tabs and windows there are.`
  - the name is a tab, and the tabbed interface has been turned off with tabs open (the tab
    is still there and `xschem windows` lists it, but only a window of its own can be gone
    to). Only a script's `set tabbed_interface 0` makes that state: the menu entry View >
    Tabbed interface is grey as long as a tab or a second window is open, so the sentence
    names the variable:
    `xschem new_schematic switch .x1.drw: the switch was not made, because that name is a tab, and the tabbed interface is turned off. Turn it on again (set tabbed_interface 1) and ask again, or name a window. xschem windows lists the tabs and windows there are.`
  - a name that is known while its window is not there to go to (a window that is being
    closed):
    `xschem new_schematic switch .x1.drw: the switch was not made, because the window of that name is not there any more. xschem windows lists the tabs and windows there are.`
  The short form `xschem switch <window>` says the same under its own words (`xschem switch
  .x1.drw: the switch was not made, ...`). The same message sent again once the window is
  free switches, writes the second sheet's netlist and answers `sheetB.sch`.
- **The two doors.** The command port (`xschem_getdata`) answers the sentence on the socket,
  as it answers every error. A `--pipe` session that keeps a session log (`stdin_repl_read`)
  writes the sentence to its standard error and goes on with the next line, as for every
  error.
- **What counts as the message's own switch**: a switch that is a command of the message
  itself. That is one written at the message's top level (a plain line, after a `;`, in a
  bracket, with the window's name in a variable), and one written out in the body of a
  command of the message (`if`, `foreach`, `while`, `catch`, `eval {...}`, `uplevel #0
  {...}`, also one inside the other). The switch may stand on a continued line (a backslash
  at the line's end), at the top level and inside a body alike: the commands are compared as
  Tcl reads them, with one blank for the backslash, the line end and the blanks after it. A
  message that catches the error itself goes on with its own text.
- **What runs while the message waits is not the message**, whatever its text. A message can
  wait (a `vwait`, an `update`, a run in the foreground); a timer's script, an idle script, a
  key, a file event, a window's close button and the end of a run are carried out meanwhile.
  Their switch answers 1 as it always did, also where its letters are the same as a command
  of the message. So the main window's close button of the windows interface, whose own
  script holds `xschem new_schematic switch .drw`, works during a waiting message that holds
  the same words (driven with a real pointer on the window manager's close button); and a
  message that puts off its own switch (`after idle {...}`) and waits
  for it gets its answer as before. xschem tells the two apart by where Tcl carries the call
  out (its frames), not by the text.
- **A script asks for the error with one word.** `-strict`, last in the call, after the
  window's name and whatever follows it:

      xschem new_schematic switch .x1.drw -strict
      xschem new_schematic switch .x1.drw {} 0 -strict
      xschem switch .x1.drw -strict

  With the word a switch that is made answers 0 as before, and one that is not made raises
  the sentence above. It is written down for script authors in `src/xschemrc`, beside
  `xschem_listen_port`, and in the command reference (`doc/xschem_man/developer_info.html`).
- **The word in any other place of the call is an error that says where it goes**, for every
  caller, and nothing is switched: before the sub-word (`xschem new_schematic -strict switch
  <window>`, which answered 2 with nothing said), before the name, before the draw word,
  twice, or alone
  (`xschem switch -strict`: the word with no name before it; a call with no name is an error
  already, and no tab or window is named `-strict`):
  `xschem new_schematic switch: the word -strict is read only as the last word of the call, after the name of a tab or window, and once (xschem new_schematic switch <window> [file [draw]] -strict). A file that is really named -strict is given as ./-strict. Nothing was changed.`
  Before, the word in a wrong place was taken for a name, a file or the draw word, and the
  author got the answer 1 with nothing said.
- **Every other caller keeps the answer.** Without the word, a `--script` file, a file given
  to `source`, a proc (the program's own and a user's), a key, a menu entry and a timer get 1
  for a switch that was not made and 0 for one that was, and nothing is raised. That holds
  while a client's message is being carried out too: a proc the message calls and a file the
  message reads are not the message. A second message that arrives while the first one waits
  is a message: its own switch gets the error, and the first message goes on after it as it
  would have.
- **A switch to the window that is current raises nothing**, busy or not, with the word or
  without, by the window's name or by its sheet's: the caller is where it asked to be. While
  that window is busy the switch still answers 1, as before.
- **The session log.** A message that ended with the error, none of whose commands wrote a
  line of its own, is written as the port and the pipe write every message that failed: each
  of its lines a comment (`# failed: xschem new_schematic switch .x9.drw`, `# set ...`), none
  of them live. Before, such a message went through and its text was written live, the
  switch that was never made among it. Where a command before the refused switch wrote its
  own line (a netlist), that line is live, as it was carried out, and no comment is added. A
  message "switch that is not made, then netlist" left one live line before, the netlist's
  (the session did write that netlist, of the wrong sheet: the fault), and now leaves the
  message as comments. A replay writes no netlist either way. A message that goes through
  writes the lines it wrote before; a script's switch with the word, refused, writes none; a
  line with the word that was made is written as sent and is carried out at a replay.

## Every way the switch says no

| What stops it | Where (`src/xinit.c`, `src/scheduler.c`) | For a client's message, and with `-strict` |
|---|---|---|
| A command is under way in the current window (its busy count is up) | the first test of `switch_window()` and of `switch_tab()` | the error, first sentence; nothing where the window asked is the current one |
| The same, and the name asked is not there either | the same first test | the first sentence: the switch's own order is kept; asked again with the window free, the second sentence |
| No tab or window of that name (a name or a sheet's file name) | `get_tab_or_window_number()` answers -1 in both | the error, second sentence |
| `previous` in the windows interface | `switch_window()` | the error, third sentence |
| `previous` with tabs | `switch_tab()` goes to the tab noted before, or to the main one | it arrives (0), or it is the current one: no error |
| The name is a tab that is not in front, and the tabbed interface is turned off | `switch_window()` finds no window of that path: a tab has none | the error, fourth sentence (with no display that switch is made) |
| The name is known and its window is gone (a window being closed) | `switch_window()` finds no window of that path | the error, fifth sentence (read in the code, not driven) |
| No name, or an empty one | the `new_schematic` and `switch` branches of `scheduler()` | an error for every caller already (issues 2232 and 2314); as it was |
| A line of a session log that is being given again and names a tab that is not there, or that shows another sheet | the replay's own stops (issues 2232, 2358, 2363), before the switch | as they were: they raise at a replay only |
| `switch_no_tcl_ctx` and `switch_visit`, the engine's own visits for a redraw | `new_schematic()` | no error: they answer a count, and no message is meant to send them |

## Limits

- A `--pipe` session with NO session log (`--nolog`) has its lines read by Tcl's own reader,
  which marks nothing: there the line goes on after a switch that was not made, as before.
  A client on such a pipe writes `-strict`.
- A switch in a proc (also one the message itself defines, and one that evaluates a body it
  was handed), in a file the message reads, inside `namespace eval` or a plain `apply`, or in
  a text the message builds and then evaluates (`eval $text`) answers 1 as before; the word
  `-strict` gives the error there. Two shapes raise by their letters all the same, because
  Tcl carries their script out at the top level and the script is written in the message's
  own command: `apply {{} {uplevel #0 {...}}}` and `lsort -command {...}`.
- A variable's trace whose script is the switch command itself and ends in a comment sign
  (`{xschem new_schematic switch .x1.drw ;#}`), set off by the message's own write of that
  variable, is taken for the message's own where its letters are a piece of the message: Tcl
  shows nothing between the two there. Without the comment sign Tcl's three added words make
  the call another call, and nothing is raised. No trace of the program is written that way
  (each calls a proc).
- Where the message's own command that WAITS holds the script the event loop then runs
  (`vwait [after 1 {xschem new_schematic switch .x9.drw} ; ...]`: nobody writes it), that
  script's switch is taken for the message's own: it is written in the command that waits.
- Other spellings of the word (`-STRICT`, `--strict`) are words like any other: a file's
  name or the draw word, the answer as before.
- A session log that holds a line with the word cannot be given again by a build older than
  the word: that build stops at the line, says so and changes nothing.
- A message with no switch is carried out on whatever window is current, also in the middle
  of another window's wait, as before.
- Only `xschem new_schematic switch` and `xschem switch` are covered. A message that closes
  or makes a tab and goes on reads the answer as before.
- The sentence names the current window by its name and by its sheet's file; for a
  Waveforms window that is the name of its own empty sheet.
- The port evaluates what has arrived when it reads, answers and closes (older): of a
  message that arrives in two pieces the first piece is carried out and answered, and the
  second piece is not carried out.
- Where the Tcl in use has no `info frame` (older than 8.5), a message's switch answers 1 as
  before; the word works there.

## Open

1. **The word and its place**: `-strict`, last in the call. The other choices: another
   spelling; a word before the window's name.
2. **A switch to the window that is current, while that window is busy, raises nothing** and
   the message goes on in the busy window. The other choice is the wider one that was not
   asked for: a message that arrives while a window waits is answered with one sentence and
   not carried out at all.
3. **A `--pipe` session with no session log** is not covered (first limit). The other choice:
   xschem reads the pipe itself there too, which changes how every such session's lines are
   read.
4. **A proc the client itself defined, and a file it reads, need the word.** The other choice:
   everything that runs under a message, the program's own procs excepted, gets the error;
   that needs a list of the program's own procs or a mark in each.

## Rows

`tests/headless/test_client_switch_that_does_not_arrive_2376.tcl`, every arm: P (the command
port with a real socket: the case above for a tab and for a window of its own, the short
form, no such window, the same message once the window is free, a message with no switch, a
switch that arrives, a switch to the current window, a refused switch before a save: the
sheets' files and the unsaved mark as they were, a switch written inside a command of the
message, the same on a continued line, a message with a lone brace in a comment line), S (a script with and without the word, in a proc, with a busy current window,
`previous`, a name that is not there asked while the window is busy), W (the word in a wrong
place, and what is not the word), T (a tab asked for while the tabbed interface is turned
off; a display), K (what stays: a proc and a timer's script during a message that waits,
also a timer's script with the message's own letters, and one with the first message's
letters while a second message waits; a second message during the first one's wait; a proc
and a file the message uses; the script after a message that failed; a timer's script that
is a command of the message but for the message's continued line), C (the pipe's reader
in the process and by a child xschem, with a session log and with none; a line on the pipe
that failed while a message on the port waits; a switch on a continued line in a body), R (the rule's proc not there, or failing:
the old answer), X (a message that puts off its own switch and waits for it), F (the main
window's close script of the windows interface during a message that waits; a display), L
(the session log, with `--logdir`). The fifth sentence (a name known, its window gone) has
no row.
