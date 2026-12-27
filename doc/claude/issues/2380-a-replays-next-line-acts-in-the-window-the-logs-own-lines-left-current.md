# 2380 — While a session log is given again, its next line acts in the window the log's own lines left current, not in one the pointer made current meanwhile

**STAMP:** `v1 claim=fixed tree=5c4b0a0c4 stamped=2026-12-26 fix=taken open=1`

A line of a session log names no window: it acts in the current one, and the current window
is the one whose drawing area the pointer went into last. With two schematic windows, a
pointer that rested over the other window's sheet while a log was given again could make
that window the current one in the middle of the replay, and every later line of the log
then acted on the other sheet, with no word. Now a line of the log is carried out in the
window the log's own lines left current; where that window cannot be made current again the
line is not carried out and the replay stops with one sentence. Suite:
`tests/headless/test_replay_stays_in_the_window_its_lines_left_2380.tcl` (registered, both
lists).

## What a designer did and saw

Two schematic windows, `sheetA.sch` in the upper one and `sheetB.sch` in the lower one. A
log is given again from the upper window (Tools > `Replay action log...`, or
`replay_action_log_run <file>` typed in the Command window). Seen with a real pointer:

- A line of the log brings a form up: the text's form (`xschem place_text`), the image's
  file chooser (`xschem add_image`). The form comes up where the pointer is, and it lies
  partly over the lower window's sheet. The form is left by a key. Its going leaves the
  pointer over the lower window's sheet.
- The lines right after the form still act on `sheetA.sch`: the lines of a log run back to
  back and none of them reads what the pointer did meanwhile. Measured for the lines a
  session writes for a wire, a text, an instance, a selection, a move, a copy, a delete, an
  undo, a zoom, a save, a netlist, a search, a property, a print, a way up, the Calculator,
  the Results Browser, the Library Manager: the window stays.
- The first line that waits and reads the editor's events while its window is not busy
  makes the lower window the current one: a typed `delay 200`, an `update` (the two that
  were measured). Every line after it acts on `sheetB.sch`: three wires of the log were
  drawn there.
- At such a line every door of a hand did the same, without any form: the pointer onto the
  lower window's sheet, a click there, a key typed with the keyboard in the lower window,
  a click on another tab of the main window, a press on the lower window's menu bar or on a
  button of its toolbar.
- The log's own window closed by its corner, while a form of one of its lines stood or
  while a line waited: the lines the log wrote for that window's sheet were drawn on the
  sheet of the window the editor made current.

Nothing was said at any of these. While a form of a line stands, the pointer, a click, a
key, a tab's click and the bars of another window change nothing: the form's window is
marked busy, or the form holds the pointer. The close of the log's window is not held back.

After the replay's last line the window under the pointer becomes the current one. That is
the editor's rule everywhere and it is unchanged.

## What it does now

While a log is being given again, a change of the current window that a hand made is noted:
the window the place was taken from, and the one it was left in. Before the next line of the
log is carried out, the first one is made the current one again, the way the pointer makes
a window current (no line is written to any log; the Command window's pane shows its usual
line `window <n> activated: <sheet>`), and it is asked that it is the current one. Then the
line is carried out there.

- **Whichever door it was.** The note is not taken door by door: at the start and at the
  end of every command of the editor the current window is compared with the one found the
  time before, so the command whose own work changed it is known. The pointer onto a
  sheet, a click there, a key typed in another window, a click on a tab, the key that
  turns the tab, a press on a menu bar or a toolbar, the keyboard given to a window, the
  close of a window or of a tab are all commands of the editor.
- **A change is a hand's where the log is waiting**: a command that waits for events (the
  wait of a form, a `delay`, an `update`) is under way between the command that made the
  change and the line of the log. A wait inside the very command that made the change (the
  notice of a sheet that cannot be opened, in a line that makes a window) does not make
  the change a hand's. What a line or a
  procedure of the log does itself is the log's own: a line that
  names a window (`xschem new_schematic switch <window> <file>`), that makes a tab or a
  window, that closes its own window or tab, moves the place as it did, and ends a note.
- **A look into another tab and back** (the tab menu does it) leaves no note; two windows
  crossed in one wait are one note, and the window the first change took the place from is
  the one the next line gets.
- **While a line waits, the hand's window is the hand's.** Nothing is taken back during the
  wait itself; the window comes back before the next line of the log.
- **Only the lines of the file that is being given again** are held to the window: not the
  commands of an event (a key, a click, a redraw), not the commands of a procedure. The
  same lines given to `source`, with no replay under way, are not held.
- **A line of the log that itself names a window is carried out as it always was**, with
  no way back before it and no stop: it says where it goes. Where it got there, the note
  ends and the lines after it act in the window it named.
- **The note ends with the replay.** One that still stands when the last line is done is
  dropped by the first command after it.
- **The other window can be a Waveforms window.** While the pointer rests on it during a
  wait its own context is the current one, as ever; the log's next line goes to the log's
  window, not to the sheet nobody made that a Waveforms window keeps.

Where the window cannot be made current again, the line is not carried out and the replay
stops there as at any line it cannot carry out: the door answers 0, the Command window's
pane gains the line `# replay STOPPED in {<the log>}: ` with the sentence, and the status
line of the window that is current says
`The replay stopped: its window could not be made current again; see the Command window`.
The sentence names the line, the sheet of the window that is current and the sheet of the
window the log was working in, each by its whole path. It is one of two:

- The window or tab the log's lines were working in was closed while the replay waited
  (by its corner, by the tab menu's `Close tab`, with the pointer on another sheet first
  or never):

      xschem wire 0 -600 100 -600: the line was not carried out. While the replay waited, another window became the current one (/work/sheetA.sch), and the window the log's lines were working in (/work/sheetB.sch) was closed: this line would be carried out on another sheet. Nothing was changed by this line. Open that sheet again, click on it, then give the lines from this one on by hand.

  The words `on another sheet` are `in another window` where the line names its window
  itself (a close, a detach) and where the two windows show one sheet.

- The window that is current is busy with a command of its own and lets nothing go:

      xschem wire 0 -600 100 -600: the line was not carried out. While the replay waited, another window became the current one (/work/sheetB.sch), and the window the log's lines were working in (/work/sheetA.sch) could not be made current again: a command is still under way in the window that is current. Nothing was changed by this line. End that command, click on the sheet the log was working in, then give the lines from this one on by hand.

**After such a stop the replay is over.** No later line of that log is carried out, and no
command of a procedure of it, also where the log holds the line that stopped in a `catch`:
each later line raises

    xschem wire 0 -700 100 -700: the line was not carried out. The replay of this log stopped at a line before this one, and no later line of the log is carried out. That line's sentence: <the sentence above>

and where a `catch` of the log swallowed every one of them the door still answers 0, with
the first sentence. What the designer does in another window meanwhile is carried out.

That long text is what a script gets. In the Command window's pane the door shows the
stop's own sentence, as at any stop, and under it one short line:

    # replay over: it stopped at line 5 (the stop above)

The line the replay ended at (`::replay_ended_at`, and the word the door's line in the
session log carries) is the line that was stopped, also where a later line raised: the
stopped line was never carried out, and a script that goes on starts there.

The note is of a window's own number (`xctx->window_number`, never given twice), so a window
that was closed and another one made at its place is not taken for it.

The code: `xschem()` (`src/scheduler.c`) asks `replay_window_sample()` at the start and at
the end of every command, which tells `replay_hold_taken` (`src/xschem.tcl`) through
`replay_window_taken()`, with the place of the command that made the change
(`replay_frame_note()`); `replay_hold_reach` says from there whether the log is waiting;
`destroy_window()` and `destroy_tab()`
(`src/xinit.c`) tell the sheet of what goes (`replay_window_closing()`); before a command
`xschem()` asks `replay_window_hold()`, which asks `replay_hold_line` and raises with
`replay_hold_stop`'s sentence; the two branches that switch ask `replay_window_named()`;
`replay_action_log` names the file whose lines are held and ends a stopped replay;
`replay_stop_line` writes the pane's two lines of a line after a stop.

## Limits

- **The hold is at a line that is an `xschem` command.** A line of the log that is another
  Tcl command (`delay 200`, `set x 1`, `update`) is carried out wherever the window stands,
  which changes nothing on a sheet; the next `xschem` line of the file brings the window
  back first.
- **A line of the log that is a procedure which draws, or a `source` of a file whose lines
  draw, is not held.** Their commands are no lines of the log: after a hand moved the
  place they act in the window the hand chose, until the next `xschem` line of the log.
  See Open 1.
- **The rest of the very line during whose wait the window moved** acts where the hand
  left it: a line that waits and then goes on in one command goes on in the other window.
  One line a session writes does so: a line that makes a new window for a sheet that
  cannot be opened. Its notice (`Unable to open file`) holds no grab; where the pointer
  crosses another window's sheet while the notice stands, that window is the current one
  when the notice is closed, and the load goes on there: that window's drawing is cleared,
  with no word (nothing on disk changes until that window is saved). The lines of the log
  after it are carried out in the new window. With tabs alone the crossing changes nothing.
- **A change is taken for a hand's by the wait alone.** A timer of the program itself that
  leaves another window current while a line of the log waits is noted like a hand's, and
  the next line goes back to the log's window. A change made with no `vwait`, `tkwait` or
  `update` under way is the log's own.
- **After the last line the pointer decides again.** A crossing that still waits when the
  replay has ended is carried out then, and the window under the pointer is the current
  one, as after any command.
- **A replay with one window is as it was**, and so is one whose lines change the tab or
  close their own tab or window (rows U4, U5, Y5).
- The hold covers every replay that goes through `replay_action_log`: the door, a typed
  `replay_action_log_run`, a script that calls it. A log given to plain `source` is not a
  replay and is not held.
- **The stop is for a line that would act on the current window.** A line that names a
  window which is not there is stopped by the rule it always had, with that rule's
  sentence.
- A log that gives another log again and holds that line in a `catch`: the inner log's
  stop ends the inner log; the outer one goes on with its next line (read in the code,
  not driven).
- **The short line of a stop is cut in a narrow window.** It needs about 650 pixels of the
  status line, which a main window narrower than about 1085 pixels does not have; the
  whole sentence is in the Command window.
- **The cost with no replay.** Every command of the editor pays two comparisons and one
  lookup of a Tcl variable more. Measured on 26 December 2026 with 200000 calls of
  `xschem get schname` and no display: 41 to 45 ms before, 51 to 63 ms after, so 0.04 to
  0.09 microseconds a command; 2000 motion steps of a move under way showed no difference.
- Without a display there are no events, and nothing is noted.

## Open

1. A procedure of the log that itself draws (a line `my_proc` whose body calls `xschem`),
   and a line `source <file>` whose file draws: their commands are no lines of the log, so
   after a hand moved the place they act in the window the hand chose, until the next
   `xschem` line of the log. Not built: no small cure was found that leaves a procedure
   which changes the window on purpose alone.

## Rows

`tests/headless/test_replay_stays_in_the_window_its_lines_left_2380.tcl`. The rows of the
display run with a second tab behind the first in the main window.

- **U** (every arm) the note: kept only while a log is being given again and only for a
  change made while a command waits, two windows crossed are one note, back where it began
  leaves none, the log's own change ends it; which command is a line of a log, and what is
  answered after a stop; the sentences; a replay with one window and one whose lines
  change the tab, as before.
- **S** (the session log on, a real pointer) a session of two windows typed in the Command
  window, a wire in each, the text's form, a line that waits, two wires; then that
  session's own log given again with the pointer resting over the other window: every wire
  where the session put it, in the window and in the saved file. **H** the session log
  gains no line of a window from the way back.
- **F** (a real pointer) the text's form left by Escape and by a text and Shift-Return, the
  image's chooser closed, each with the pointer over the other window's sheet; the pointer
  that comes onto the other sheet while a line waits; a click there. **X** two windows
  crossed in one wait.
- **K** while the line waits the window the hand went to is the current one; a key typed
  in the other window with the pointer on no sheet; the hand's change as the last thing
  inside the wait, with nothing that reads the window after it; a crossing carried out by
  a typed `update` line of the log.
- **T, M, B** a click on another tab, the key that turns the tab, the keyboard given to
  the other window with `mouse_follows_focus` off, what a menu of the other window's bar
  runs as it is posted, the rule a button of its toolbar asks first.
- **C** a line of the log that names a window, and a procedure of the log that makes
  another window current, go where they say after the pointer moved; a line that names a
  window and waits inside its own switch is still the log's own, and so is a line that
  names a window in a log whose door was pressed under an older wait; after a stop that a
  `catch` of the log swallowed no later line and no procedure of the log is carried out;
  the pane then has the stop's sentence and one short line under it, a script gets the
  whole text, and the line the replay ended at is the stopped one.
- **N** the same lines given to `source` with no replay under way are not held; after the
  log's window was closed, a line that names a window which is there is carried out and
  the lines after it act there. **E** the note ends with the replay.
- **G** the current window busy; the log's window closed while a line waited, after the
  pointer came onto the other sheet: the replay stops with the sentence and the status
  line's short one, the other sheet is as it was.
- **Y** the log's window closed by its corner with the pointer never on another sheet,
  while a line waits and while the text's form of a line stands; the log's tab closed by
  the tab menu's `Close tab`: the stop, nothing of the rest on any sheet. The other window
  closed: the replay goes on. A log that closes its own window and its own tab by its
  lines goes on.
- **W** a Waveforms window (a session opened from a saved state of the library's test cell,
  nothing simulated) is the other window: the pointer comes onto it while a line waits.
