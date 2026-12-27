# R15-B10f: while a session log is given again, its next line acts in the window the log's own lines left current (issue 2380)

Functions and procs changed or added, by full name. `src/scheduler.c`: `replay_window_sample()`,
`replay_frame_note()`, `replay_window_taken()`, `replay_window_hold()`, `replay_window_named()`,
`replay_under_way()` (new, static), `replay_window_closing()` (new, declared in `src/xschem.h`),
`xschem()` (the sample and the hold before a command is carried out, the command's place noted,
the sample after it, one call in its `new_schematic` branch and one in its `switch` branch). `src/xinit.c`: `destroy_window()`, `destroy_tab()` (one line each). `src/xschem.tcl`:
`replay_hold_reach`, `replay_hold_taken`, `replay_hold_closing`, `replay_hold_line`,
`replay_hold_stop` (new), `replay_action_log` (the file whose lines are held is named around its
`source`; a stop that a `catch` of the log swallowed still ends the replay as a line that failed; the
line the replay ended at is the stopped one), `replay_stop_line` (the pane's two lines of a line
after a stop).
New globals `::replay_hold_mark`, `::replay_hold_files`, `::replay_hold_sheet`,
`::replay_hold_stopped`, `::replay_hold_at`. No line of `src/callback.c` and none of `src/ciw.tcl`.

Three commits: the first build, the change after its second reading (the section "What the first
build did not hold"), and a small one after the closing read (the section "After the closing read").
The sections below say what the tree does after all three.

## What was asked

Cards 1098 and 1129, asked for by the user on 23 December 2026. The fault, seen by a closing reader
of issue 2373: a replay runs with two schematic windows open; a line of the log opens a form (Insert
text, the image chooser) and the form is closed while the pointer is over the other window; that
window becomes the current one and the rest of the log acts there. To build: while a replay runs, the
window that is current for a line is the one the log's own lines left current; before the next line
the replay makes that window current again if something else moved it, with no line in any log, and
checks it; where it cannot be made current the replay stops at that line with one sentence, and
nothing is carried out on another sheet; outside a replay nothing changes.

## "Today", measured first on the code before

On the tree at `5c4b0a0c4`, a private display (1920x1080, openbox), a real pointer, two schematic
windows and the Command window, `mouse_follows_focus` as shipped (on):

- A hand-written log of a wire, `xschem place_text` and three wires, the form left by a key with the
  pointer over the other window's sheet: all three later wires landed in the LOG'S window, in every
  variant. With the form itself over the other sheet the other window became current at the first
  `update` after the replay had returned; with the pointer parked there outside the form nothing
  waited.
- Which line of a log reads the editor's events, with a crossing waiting: none of the lines a session
  writes for a wire, a text, an instance, a selection, a move, a copy, a delete, an undo, a redo, a
  zoom, a redraw, a netlist, a simulation's button, a save, a setting, a highlight, a property, a
  print, a way up, a search, the Calculator, the Results Browser, the Library Manager, the key list,
  an image after a text's form, a merge after a text's form. A line that makes a tab or a window ends
  in its own. `delay <ms>` and `update` read them, and the window moves.
- While the text's form stands (its window's busy mark at 2), while Merge's form stands (at 1) and
  while the image's chooser stands (it holds the pointer): the pointer onto the other sheet, a click
  there and a key there do not make the other window current. After each of them the crossing waits.
- The text's form or the image's chooser, then `update`, then three wires: the three wires on the
  OTHER sheet. That is the fault.

So what the cards call "today" needs a line that reads the editor's events while its window is not
busy. The suite's logs hold a `delay` line for it.

The replay's road does not pass `ciw_exec`: `replay_action_log_run` gives the file to
`replay_action_log`, which gives it to `source`. With two windows open the pane gains no tag of
issue 2379 for a replayed line.

## What changed

- `replay_window_sample()`, called at the start and at the end of every command of `xschem()` at
  any depth: where the current window's own number (`xctx->window_number`) is another one than at
  the sample before, the code of one command made the change (seen at a command's start: the
  command that one is carried out in; seen at its end: the command itself), and
  `replay_window_taken()` is called with the number of before and that command's place among the
  commands under way. `replay_frame_note()` asks that place (`info frame`) at a command's start,
  only while a log is being given again.
- `replay_window_taken()`: only while a log is being given again, hands the two numbers and the sheet
  of the window that lost the place to `replay_hold_taken`; where that answers 1 the engine's own mark
  `replay_hold_pending` goes up. The answer of the command that is ending stays its answer.
- `replay_hold_taken`: a change is a hand's where a command that waits for events (`vwait`, `tkwait`,
  `update`) is under way between the command that made it and the line of the log
  (`replay_hold_reach`, a walk of `info frame` outward from that command; a wait inside the command
  itself does not count): the note `{from to sheet}` is kept in `::replay_hold_mark`. A change that goes on
  from `to` moves `to` alone; changes that end where they began leave no note. A change with no such
  command between is the log's own (a line that names a window, makes a tab, closes its window; a
  procedure of the log) and ends a note. Outside a replay it keeps nothing and answers 0.
- `replay_window_closing()`, called by `destroy_window()` and `destroy_tab()` before the window goes:
  its sheet is told to `replay_hold_closing`, for the sentence of a stop.
- `replay_window_hold()`, asked by `xschem()` before every command but `xschem callback`, only while
  the mark is up: `replay_hold_line` says whether the command is a line of a file that is being
  given again (1), no such line (0: the note stands), that no log is being given again (-1: the
  note is dropped), or that the replay of this log has stopped (2). At a line: where the current
  window is the one the changes left current, the window they took the place from is made current by
  `new_schematic("switch", <its path>, "", 1)` and its number is asked; where it is not current then,
  the command raises with `replay_hold_stop`'s sentence and is not carried out; where the current
  window is a third one the note is dropped and the line is carried out there. A line that itself
  names a window (`xschem new_schematic switch <window> ...`, `xschem switch <window>`, not
  `previous`) is let through as it is: where that window is there the line is carried out as the
  code before did, where it is not the rule it always had stops it. `replay_window_named()`, called
  by the two branches after their switch, ends the note where the switch arrived.
- After a stop (`::replay_hold_stopped`: the file, the sentence, the line) `replay_hold_line` answers
  2 for every later line of that log and for every command of a procedure of it; the command raises
  with `replay_hold_stop`'s sentence `over` and is not carried out. `replay_action_log`: where the
  `source` came back without an error although a stop was kept, the replay ends as a line that
  failed, with the stop's sentence and its line.
- `replay_hold_stop`: the sentences (`gone`, `busy`, `over`) and the short line
  `The replay stopped: its window could not be made current again`. The sentence says `in another
  window` where the line names its window itself or the two windows show one sheet, else `on another
  sheet`.
- `replay_action_log`: `lappend ::replay_hold_files [file normalize $src]` before the `source`, the
  last one taken off after it. `::replay_ended_at` is the stopped line wherever a stop is kept, also
  where a later bare line raised.
- `replay_stop_line`: where the text the replay raised is a later line's (`over`), the pane gets the
  stop's own line and under it `# replay over: it stopped at line <n> (the stop above)`. What the
  replay raises is unchanged.

## What the first build did not hold, measured on it before the change

On the commit of the first build (`69f45e5ae`), a private display, a real pointer and real keys, the
second reader's three probes run again in this copy, and the suite's new rows red there first:

- the log's own window closed by its corner while a line waited, also with the text's form standing,
  and the log's tab closed by the tab menu: the rest of the log was drawn on the main window's sheet
  (rows Y1, Y2, Y3);
- a key typed in the other window while a line waited: the rest of the log on the other sheet (K2);
- a click on another tab, a press on the other window's menu bar and on its toolbar: the rest of the
  log on the other sheet (T1, M1, B1);
- a line that names a window which is there, after the pointer had moved the place and the log's
  window had been closed: a stop, where the code before carried the line out (N2);
- a log whose stopped line stood in a `catch`: the later lines were carried out, and the door
  answered 1 where every later line was caught too (C3, C4).

Green there, as controls of the new rows: T2 (the key that turns the tab), T3 (a FocusIn with
`mouse_follows_focus` off), Y4 (the OTHER window closed), Y5 (the log closes its own window and tab
by its own lines), and every row of the first build with a second tab in the main window.

## Every choice built that the request does not spell out

1. The note is taken where the current window changed, at the end of the command that changed it,
   not at a line's end and not at each door by name. Of the doors named for the change after the
   second reading, `destroy_window()` and `destroy_tab()` are also gone through by the log's own
   `xschem new_schematic destroy` and `xschem exit` lines, the keys that turn the tab run
   `next_tab` and `prev_tab`, which a log holds as lines of its own, and the tab's click,
   `menu_window_current` and `bar_press_window` end in the dispatcher's `new_schematic switch`
   branch like a log's own line: a note written at a shared place with no test of who made the
   change stops a log at its own line. The tab menu's `Close tab` of a tab that is not in front,
   the main window's close while another window is current and the `+` button go through none of
   the named doors. One sample sees every door, those nobody named too.
2. What tells a hand's change from the log's own is a waiting command between the command that
   made the change and the line of the log. A wait inside the command that made the change (in
   `load_schematic()` the `update` before the notice of a sheet that cannot be opened, in a line
   that makes a window) is not one: the first sample after a change can be the end of an event's
   command inside that wait, so the sample names the command whose code made the change and the
   walk starts there. A timer of the program itself that changes the window while a line of the
   log waits is taken for a hand's.
3. The hold covers every replay that goes through `replay_action_log`: the door, a typed
   `replay_action_log_run`, a script that calls it.
4. Where the window cannot be made current again the line is not carried out, except a line that
   itself names a window which is there: that one is carried out as the code before did.
5. A third window current (neither end of the note) is left alone: a line or a procedure of the log
   moved it after the events.
6. After a stop no line of that log is carried out, and a log that caught every one of them still
   ends as a line that failed, at the line of the stop.
7. The words of the sentences and of the short line; `in another window` in place of `on another
   sheet` where the second is not so.
8. The hold is at a command of `xschem`; a line of the log that is another Tcl command is carried
   out where the window stands.

## Rows, and how each was seen red

Suite `tests/headless/test_replay_stays_in_the_window_its_lines_left_2380.tcl`, a private display, a
real pointer, a second tab behind the first in the main window for every row of the display.

On the tree at `5c4b0a0c4`, the suite as it is now, the session log on: red U0 to U3, S1, F1 to F5,
X1, K1, H1, G2, G1, K2, T1, T2, M1, B1, T3, Y1, Y2, Y3, C3, C4, W1; green there, as controls: U4, U5
(one window; lines that change the tab), C1, C2, C5 (a line and a procedure that change the window
on purpose; a line that waits inside its own switch), N1 (outside a replay), E1, S0 (the session
itself), N2 (a line that names a window which is there is carried out), Y4 (the other window
closed), Y5 (the log closes its own window and tab).

On the first build (`69f45e5ae`), the suite without row C5, the session log on: red K2, T1, M1, B1,
Y1, Y2, Y3, N2, C3, C4; green T2, T3, Y4, Y5 and the rows of the first build.

Row C5 (a line that names a window and waits inside its own switch) was red on this change's own
first state, where the sample was taken at a command's end alone and the walk started at the command
that was ending: the two wires after the line were drawn on the first sheet. It is green on the tree
at `5c4b0a0c4`.

After the change: every row green with the session log on, on the display without it (rows S0, S1
and H1 print one `skip:` line there) and without a display (the U rows; one `skip:` line names the
rest).

Mutants of the tree as it is now, each alone, the program built again for each that changes a C
file, the suite with the session log on; after the last one the program built again and the suite
green:

| mutant | red rows |
|---|---|
| both samples dropped (`xschem()`) | S1 F1 F2 F3 F4 F5 X1 K1 H1 G2 G1 K2 T1 T2 M1 B1 T3 Y1 Y2 Y3 C3 C4 W1 |
| the samples only at the outermost command (`xschem()`) | Y2 |
| the sample at a command's start dropped (`xschem()`) | C5 |
| the place of the command that made the change not handed (`replay_window_sample()`) | C5 |
| every change counts as a hand's (`replay_hold_taken`) | U1 U5 S1 F1 F2 F3 C1 C2 C5 Y5 |
| the sheet of a window that goes not told (`replay_hold_closing`) | Y1 Y2 Y3 |
| a line that names its window not let through (`replay_window_hold()`) | N2 |
| the note not ended where the named switch arrived (`replay_window_named()`) | N2 |
| the stop not kept (`replay_hold_stop`) | U3 C3 C4 |
| a caught stop does not end the replay as a failure (`replay_action_log`) | C4 |
| the window is not made current again (`replay_window_hold()`) | S1 F1 F2 F3 F4 F5 X1 K1 H1 K2 T1 T2 M1 B1 T3 W1 |
| the question after it dropped: the line is carried out anyway (`replay_window_hold()`) | G2 G1 Y1 Y2 Y3 C3 C4 |

"The note dropped at one door" has no literal form, the note being taken at one place for all of
them: the first line of the table is every door's, and each door has its own row in it. The mutants
of the first build (the hold outside a replay, an event that goes on from the note's end, every
command a line of the log, a note kept when no log is given again, the short line dropped) were run
on that build and are in its records; they were not run again on this one.

## In the user's form

Rows S0 and S1 are a session of two windows typed key by key into the Command window's line (a
wire in each window, the text's form left by a key, a line that waits, two wires), with a real
pointer, and that session's OWN log given again by a typed `replay_action_log_run` with the pointer
resting over the other window. The second reader's three probes, run again on this tree, start the
program in the user's start form with a copy of the user's settings and press real keys and a real
pointer (the third on a screen of 1366x768 with the session log on): the nine doors of its first
probe end in the log's window or in a stop, no line after a stop is on any sheet, and the `over`
sentence is whole and in view in the Command window's pane. Not driven by a hand: Tools > `Replay
action log...` with its chooser (the typed command stood for it); the suite's own rows run on a
screen of 1920x1080 with the settings as shipped.

## Neighbouring states tried

One window; two tabs in one window and a log that changes the tab; two windows, the main one with
two tabs; three windows and two of them crossed in one wait; the text's form left by Escape and by a
text and Shift-Return; the image's chooser closed; the pointer that comes during a line that waits;
a click on the other sheet; a key in the other window; a click on another tab; the key that turns
the tab; a press on the other window's menu bar and on its toolbar; a FocusIn with
`mouse_follows_focus` off; a command of a hand in the other window during the wait; a line of the
log that names a window after the pointer moved, with the log's window there and with it closed; a
procedure of the log that makes a third window current; a line that names a window whose switch
waits before its first command, with an event's command ending inside that wait; the same lines
given to `source`; a log
whose last line waits, and a second log given after it; the current window busy; the log's window
closed by its corner during the wait and while a form of the line stands; the log's tab closed by
the tab menu; the other window closed; the log closing its own window and its own tab; a stopped
line inside a `catch`, with the later lines bare and with every later line caught; the session log
on and off; no display.
A Waveforms window as the other window (a session opened from a saved state of the library's test
cell, nothing simulated): the pointer comes onto it while a line waits (row W1).
Not tried: a tab detached to a window of its own, a replay inside a replay, the `+` button and the
main window's close during a wait, a form of a replayed line that closes over a Waveforms window.

## After the closing read

The closing read found no change of the log's own taken for a hand's and left four small things.

- The line after a stop: on the commit before (`1ef818d2f`) the pane showed the later line's whole
  text with the stop's sentence inside it (twelve pane lines at 1366x768, the first out of view) and
  `::replay_ended_at` named the later line. Rows C7 and C8 red there first (the pane's line after
  the stop's was the door's note of applied lines; the line was 6, not 5); row C3 now names the
  log in the stop's line, so that it reads the stop's own sentence. Green after.
- Three things the sample rests on, each with a mutant of the closing read:

  | mutant | red rows |
  |---|---|
  | the walk begun two frames below the command's place, not one (`replay_hold_reach`) | C6 |
  | `update` no longer a wait (`replay_hold_reach`) | K4 |
  | the sample at a command's end dropped (`xschem()`) | none: every row green |

  The third cannot be turned red by a row on this code. Measured: inside one `xschem new_schematic
  switch_no_tcl_ctx <window>` Tcl runs four commands of the dispatcher after the change
  (`xschem get schname` twice in Tcl text the engine evaluates itself, `xschem get
  current_win_path` and `xschem get schname` in `set_tab_names`), inside one `xschem
  new_schematic switch` thirteen. The sample at the START of the first of them sees
  the change and gives it to the command it is carried out in, so the sample at a command's end
  is the first to see a change only where a command runs none after it, and the engine has no
  such command. Row K3 (the pointer comes onto the other sheet as the last thing inside the wait,
  nothing reads the window after it) holds the case itself and is green with and without that
  mutant; a second form of it (a bare `switch_no_tcl_ctx` as the last thing) was green under the
  mutant too and was taken out again.

## Gaps I know of

- A procedure of the log that itself draws, and a `source` of a file whose lines draw, act where the
  hand left the place until the next `xschem` line of the log (issue file, Limits and Open 1).
- The rest of the very line during whose wait the window moved goes on where the hand left it. One
  line a session writes does so, measured by the closing read on this code with two windows and a
  real pointer: a line that makes a new window for a sheet that cannot be opened; the window the
  pointer crossed while the notice stood has its drawing cleared (18 wires before, none after), and
  the log's later lines are carried out in the new window (issue file, Limits).
- After the last line the pointer decides again, as before.
- A timer, an idle script or a file event of the program itself that changes the current window
  while a line waits is taken for a hand's: the next line is carried out in the window the log's
  lines left. Read by the closing read with the lanes joined (the Simulate's own callback, ASE-L's
  end of a run, the Waveforms window's redraws: each goes and comes back, which leaves no note); not
  driven.
- Row C5 is a stand-in (a renamed `restore_ctx` that waits). The road it stands for was driven by
  the closing read on this code: `xschem new_schematic create {} <a sheet that cannot be opened>`,
  the notice closed by its button and by a real click: both wires after the line on the new tab, no
  note, the door's answer 1.
- The place of a command (`info frame` at its start, the walk one frame below) is held by row C6
  now. The sample at a command's end is held by no row (the section above).
- The cost with no replay, measured by the closing read: 200000 calls of `xschem get schname`
  without a display took 41 to 45 ms before and 51 to 63 ms after (0.04 to 0.09 microseconds a
  command); 2000 motion steps of a move showed no difference.
- Doors the one sample covers and no row drives: the `+` button, the main window's close with tabs,
  the window list's entries, the detach doors, the Cadence keys' hop, ASE-L's raise entries, the tab
  menu's other entries. Read only, by the closing read too: each ends in a command of the dispatcher.
- The stop at a current window that is busy is reached in the suite by a busy mark set by the row,
  not by a hand's road (read by the closing read: it needs a mark that stands with no wait under
  way; not driven).
- A replay inside a replay: driven by the closing read (the inner log's window closed by a hand
  while the inner log waits: the inner log stops, the outer one stops at its door line, nothing
  drawn elsewhere); no row.
- The rows run with the settings as shipped at 1920x1080; the user's start form and settings were
  driven by the readers' probes only.
- The mutants of the first build that the second change did not run again were run by the closing
  read on the final code: each turns rows red, one stands the suite to its timeout.
- The short line of a stop is cut in a narrow main window (it needs 651 pixels of the status line by
  the second reader's measure); the sentence in the Command window's pane is whole.
- No whole regression was run by this item; of the registered suites that name
  `replay_action_log` only the family lists of the three changes ran.

## Join

- `src/scheduler.c`: one block (a comment, the `static int` lines, `replay_under_way()`,
  `replay_window_taken()`, `replay_window_sample()`, `replay_frame_note()`, `replay_window_closing()`,
  `replay_window_named()`, `replay_window_hold()`) above `static int xschem_depth = 0;`; a forward
  declaration of `replay_window_named()` before `static int replay_mapped = 0;`. In `xschem()`: the
  call `if(replay_window_hold(interp, argc, argv) != TCL_OK) return TCL_ERROR;` after the test of
  `argc < 2`, before `++xschem_depth;`, and the sample one line before it; two lines after
  `++xschem_depth;` (the command's place, the depth of a window's own line); two lines after the
  `switch(argv[1][0])` statement, before `if(xschem_depth == 1) log_front_command_end();`; in the
  `new_schematic` branch one line before the test of `switch_refused()`; in the `switch` branch one
  line after its call of `new_schematic("switch", ...)`. The branches live in the
  `xschem_cmds_<letter>()` functions: a `return` in one of them comes back to `xschem()` and to the
  sample. A `return` added to `xschem()` itself between `++xschem_depth;` and its last lines would
  leave the sample out for that command: the next command's sample sees the change, one command
  late. The join's grep:
  `/usr/bin/grep -c 'replay_window_hold(interp, argc, argv)' src/scheduler.c` answers 1.
- `src/callback.c`: no line; the two lines of the first build are gone again.
- `src/xinit.c`: one line in `destroy_window()` and one in `destroy_tab()`, each before
  `text_unworked_forget(-2);`.
- `src/xschem.h`: one `extern` line after `window_form_elsewhere`'s.
- `src/xschem.tcl`: one block (a comment, the `set` lines of the globals, the procs) above the comment
  `## Issue 2363: THE REPLAY KEEPS THE SESSION'S NAME`; in `replay_action_log` one line after
  `lappend ::replay_files_under_way`, and after the `catch` of the `source` the lines that name
  `held_`; in `replay_stop_line` the lines that name `over_`, before its first `set line`.
- `tests/run_regression.tcl`: one line after
  `"headless/test_a_replay_goes_on_at_a_window_whose_name_is_shifted_2363"` in each list.
  `doc/claude/issues/NUMBERING.md`: one line after the line of 2379; the pointer line untouched.
  `src/startup_quiz_bank.tcl`: the question `replay-line-stays-in-its-window` after
  `replay-follows-window-name-of-log`, topic `Separate windows`.
  `doc/claude/TEST_LESSONS.md`: one section after the section of issue 2373.
- A row of another item that gives a log again beside a second window and expects a later line of
  the log to act in the window a HAND chose during the replay (the pointer, a key, a tab's click, a
  menu's press) now finds it in the log's window; a row that expects the rest of a log to be carried
  out after its window was closed by a hand finds a stop.
