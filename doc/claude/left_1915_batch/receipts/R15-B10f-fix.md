# R15-B10f: while a session log is given again, its next line acts in the window the log's own lines left current (issue 2380)

Functions and procs changed or added, by full name: `replay_window_taken()` (new, `src/scheduler.c`,
declared in `src/xschem.h`), `replay_window_hold()` (new, static, `src/scheduler.c`), `xschem()`
(`src/scheduler.c`: one call before a command is carried out), `callback()` (`src/callback.c`: the
window's number read on entry, one call before its last `return`), `replay_hold_taken`,
`replay_hold_line`, `replay_hold_stop` (new, `src/xschem.tcl`), `replay_action_log` (`src/xschem.tcl`:
the file whose lines are held is named around its `source`). New globals `::replay_hold_mark`,
`::replay_hold_files`. No line of `src/ciw.tcl`.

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

- `callback()`: the number of the window that is current when the event arrives
  (`xctx->window_number`) is kept; before the function's last `return`, where the number is another
  one, `replay_window_taken()` is called with the number of before.
- `replay_window_taken()`: hands the two numbers and the sheet of the window that lost the place to
  `replay_hold_taken`; where that answers 1 the engine's own mark `replay_hold_pending` goes up.
- `replay_hold_taken`: while `::replay_files_under_way` is not empty keeps `{from to sheet}` in
  `::replay_hold_mark`. An event that goes on from `to` moves `to` alone; a note whose two ends are
  one window is no note. Outside a replay it keeps nothing and answers 0.
- `replay_window_hold()`, asked by `xschem()` before every command but `xschem callback`, only while
  the mark is up: `replay_hold_line` says whether the command is a line of a file that is being
  given again (1), no such line (0: the note stands) or that no log is being given again (-1: the
  note is dropped). At a line: where the current window is the one the events left current, the
  window they took the place from is made current by `new_schematic("switch", <its path>, "", 1)`
  and its number is asked; where it is not current then, the command raises with
  `replay_hold_stop`'s sentence and is not carried out; where the current window is a third one the
  note is dropped and the line is carried out there.
- `replay_hold_line`: the frame of the command is of type `source` and its file is one of
  `::replay_hold_files`.
- `replay_hold_stop`: the two sentences (`gone`, `busy`) and the short line
  `The replay stopped: its window could not be made current again`.
- `replay_action_log`: `lappend ::replay_hold_files [file normalize $src]` before the `source`, the
  last one taken off after it.

## Every choice built that the request does not spell out

1. The note is taken at the event that moved the window, not at a line's end. A line's own change
   of window is then never taken for the pointer's, and no list of lines that change the window is
   kept.
2. The hold covers every replay that goes through `replay_action_log`: the door, a typed
   `replay_action_log_run`, a script that calls it.
3. Where the window cannot be made current again the line is not carried out whatever it is, also a
   line that names a window itself.
4. A third window current (neither end of the note) is left alone: a line or a procedure of the log
   moved it after the events.
5. The words of the two sentences and of the short line.
6. The hold is at a command of `xschem`; a line of the log that is another Tcl command is carried
   out where the window stands.

## Rows, and how each was seen red

Suite `tests/headless/test_replay_stays_in_the_window_its_lines_left_2380.tcl`, a private display, a
real pointer. On the tree at `5c4b0a0c4`, the suite as committed, the session log on: red U0 to U3,
S1, F1 to F5, X1, K1, H1, G2, G1, W1; green there, as controls: U4, U5 (one window; lines that
change the tab), C1, C2 (a line and a procedure that change the window on purpose), N1 (outside a
replay), E1, S0 (the session itself). W1 there: with the Waveforms window current after the wait
the door answered 0 and the log's sheet held the first wire alone. With this change's Tcl on the
binary of before (the suite of an hour earlier): F1 to F5, X1, K1, G2, G1 red.

After the change: every row green with the session log on, on the display without it (rows S0, S1
and H1 print one `skip:` line there) and without a display (the U rows; one `skip:` line names the
rest).

Mutants, each alone, the program built again for each, the suite with the session log on:

| mutant | red rows |
|---|---|
| the window is not made current again (`replay_window_hold()`) | S1 F1 F2 F3 F4 F5 X1 K1 C1 H1 |
| the question after it dropped: the line is carried out anyway (`replay_window_hold()`) | G2 G1 |
| the note not let go where a third window is current (`replay_window_hold()`) | C2 |
| the hold acts outside a replay, any sourced line counts (`replay_hold_taken`, `replay_hold_line`) | U1 U2 S0 S1 F4 F5 X1 K1 C1 C2 N1 E1 H1 G2 G1 |
| an event that goes on from the note's end starts a new note (`replay_hold_taken`) | U1 X1 |
| every command counts as a line of the log (`replay_hold_line`) | U2 F4 F5 X1 K1 C1 C2 E1 H1 G2 G1 |
| a note kept when no log is being given again (`replay_window_hold()`) | E1 |
| the event's note dropped (`callback()`) | S1 F1 F2 F3 F4 F5 X1 K1 H1 G2 G1 |
| the short line dropped (`replay_hold_stop`) | G2 G1 |

"The note taken before the line instead of after" has no literal form here, the note being taken at
the event: its neighbours are the third, the fifth and the last line of the table.

The short line in rows G2 and G1, and row W1, were added after the table's first eight runs. The
first mutant was run again with them (W1 red beside the rows above); the ninth was run with them.
The other seven were not run again: W1 is one more row of the kind of F4.

## In the user's form

Rows S0 and S1 are a session of two windows typed key by key into the Command window's line (a
wire in each window, the text's form left by a key, a line that waits, two wires), with a real
pointer, and that session's OWN log given again by a typed `replay_action_log_run` with the pointer
resting over the other window. Not driven by a hand: Tools > `Replay action log...` with its chooser
(the typed command stood for it), the user's own settings and start line, a screen of 1366x768 (the
item adds no form; its sentence is a line of the Command window's pane, which wraps).

## Neighbouring states tried

One window; two tabs in one window and a log that changes the tab; two windows; three windows and
two of them crossed in one wait; the text's form left by Escape and by a text and Shift-Return; the
image's chooser closed; the pointer that comes during a line that waits; a click on the other sheet;
a command of a hand in the other window during the wait; a line of the log that names a window after
the pointer moved; a procedure of the log that makes a third window current; the same lines given to
`source`; a log whose last line waits, and a second log given after it; the current window busy; the
log's window closed by its corner during the wait; the session log on and off; no display.
A Waveforms window as the other window (a session opened from a saved state of the library's test
cell, nothing simulated): the pointer comes onto it while a line waits (row W1).
Not tried: a tab detached to a window of its own, a replay inside a replay, a key in the other
window, a key that turns the tab, a click on the tab bar, a press on a menu of the other window, a
form of a replayed line that closes over a Waveforms window.

## Gaps I know of

- A procedure of the log that itself draws acts where the pointer left the place until the next
  `xschem` line of the file (issue file, Open 1).
- A hand's change of window that is no event of a drawing area is not noted: a click on the tab bar,
  a press on a menu or a toolbar button of another window, the window manager's close of the current
  window (Open 2).
- The rest of the very line during whose wait the window moved acts where the events left it.
- After the last line the pointer decides again, as before.
- A key in the other window, a key that turns the tab and a FocusIn go through the same two lines of
  `callback()` as the crossing and the click; no row drives them.

## Join

- `src/scheduler.c`: one block (a comment, `static int replay_hold_pending`, `replay_window_taken()`,
  `replay_window_hold()`) above `static int xschem_depth = 0;`, and in `xschem()` the two comment
  lines and the call `if(replay_window_hold(interp, argc, argv) != TCL_OK) return TCL_ERROR;` after
  the test of `argc < 2`, before `++xschem_depth;`. The join's grep:
  `/usr/bin/grep -c 'replay_window_hold(interp, argc, argv)' src/scheduler.c` answers 1.
- `src/callback.c`, in `callback()`: `int window_before = xctx->window_number;` after
  `unsigned long key_time = key_time_given;`, and
  `if(xctx->window_number != window_before) replay_window_taken(window_before);` before the last
  `return 0;`. An item that adds a `return` to `callback()` after the place where the window can
  change must call `replay_window_taken()` before it. The function keeps its name and its first line
  (`tests/headless/wvkey_engine.tcl` reads its body).
- `src/xschem.h`: one `extern` line after `window_form_elsewhere`'s.
- `src/xschem.tcl`: one block (a comment, two `set`, three procs) above the comment
  `## Issue 2363: THE REPLAY KEEPS THE SESSION'S NAME`; in `replay_action_log` one line after
  `lappend ::replay_files_under_way` and one after `set ::replay_ended_at`.
- `tests/run_regression.tcl`: one line after
  `"headless/test_a_replay_goes_on_at_a_window_whose_name_is_shifted_2363"` in each list.
  `doc/claude/issues/NUMBERING.md`: one line after the line of 2379; the pointer line untouched.
  `src/startup_quiz_bank.tcl`: the question `replay-line-stays-in-its-window` after
  `replay-follows-window-name-of-log`, topic `Separate windows`.
  `doc/claude/TEST_LESSONS.md`: one section after the section of issue 2373.
- A row of another item that gives a log again beside a second window and expects a later line of
  the log to act in the window the POINTER chose during the replay now finds it in the log's window.
