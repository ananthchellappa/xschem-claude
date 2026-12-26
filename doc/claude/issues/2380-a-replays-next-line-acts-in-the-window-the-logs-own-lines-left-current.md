# 2380 — While a session log is given again, its next line acts in the window the log's own lines left current, not in one the pointer made current meanwhile

**STAMP:** `v1 claim=fixed tree=5c4b0a0c4 stamped=2026-12-26 fix=taken open=2`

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
- The same without any form: the pointer moved onto the lower window's sheet while such a
  line waited, or a click there while it waited.

Nothing was said at any of these. While a form of a line stands, the pointer cannot do it:
the form's window is marked busy, or the form holds the pointer, and a visit of the other
window only redraws it.

After the replay's last line the window under the pointer becomes the current one. That is
the editor's rule everywhere and it is unchanged.

## What it does now

While a log is being given again, an event of a drawing area that leaves another window
current than it found is noted: the window it took the place from, and the one it left it
in. Before the next line of the log is carried out, the window the events took the place
from is made the current one again, the way the pointer makes a window current (nothing is
written to any log, no line is echoed), and it is asked that it is the current one. Then the
line is carried out there.

- **The log's own changes of window stand.** A line of the log that names a window
  (`xschem new_schematic switch <window> <file>`), that makes a tab or a window, or a
  procedure of the log that makes another window current, moves the place as it did: where
  the current window is neither the one the events left current nor the one they took the
  place from, something of the log moved it after them, and it is left where it is.
- **Two windows crossed in one wait** are one note: the window the first event took the
  place from is the one the next line gets. Events that end where they began leave no
  note.
- **While a line waits, the hand's window is the hand's.** Nothing is taken back during the
  wait itself; the window comes back before the next line of the log.
- **Only the lines of the file that is being given again** are held to the window: not the
  commands of an event (a key, a click, a redraw), not the commands of a procedure. The
  same lines given to `source`, with no replay under way, are not held.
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

- The window the log's lines were working in was closed while the replay waited:

      xschem wire 0 -600 100 -600: the line was not carried out. While the replay waited, another window became the current one (/work/sheetA.sch), and the window the log's lines were working in (/work/sheetB.sch) was closed: this line would be carried out on another sheet. Nothing was changed by this line. Open that sheet again, click on it, then give the lines from this one on by hand.

- The window that is current is busy with a command of its own and lets nothing go:

      xschem wire 0 -600 100 -600: the line was not carried out. While the replay waited, another window became the current one (/work/sheetB.sch), and the window the log's lines were working in (/work/sheetA.sch) could not be made current again: a command is still under way in the window that is current. Nothing was changed by this line. End that command, click on the sheet the log was working in, then give the lines from this one on by hand.

The note is of a window's own number (`xctx->window_number`, never given twice), so a window
that was closed and another one made at its place is not taken for it.

The code: `callback()` (`src/callback.c`) tells `replay_window_taken()` where an event left
another window current than it found; `replay_hold_taken` (`src/xschem.tcl`) keeps the note
while a log is being given again; `xschem()` (`src/scheduler.c`) asks `replay_window_hold()`
before a command, which asks `replay_hold_line` whether the command is a line of the log
and raises with `replay_hold_stop`'s sentence; `replay_action_log` names the file whose
lines are held.

## Limits

- **The hold is at a line that is an `xschem` command.** A line of the log that is another
  Tcl command (`delay 200`, `set x 1`, `update`) is carried out wherever the window stands,
  which changes nothing on a sheet; the next `xschem` line of the file brings the window
  back first. See Open 1 for a procedure of the log.
- **The rest of the very line during whose wait the window moved** acts where the events
  left it: a line that waits and then draws in one command draws on the other sheet. No
  line a session writes was found to do so.
- **Only events of a drawing area are noted** (the pointer onto a sheet, a key or a press
  there, a key that turns the tab). See Open 2 for the other ways a hand changes the
  window.
- **After the last line the pointer decides again.** A crossing that still waits when the
  replay has ended is carried out then, and the window under the pointer is the current
  one, as after any command.
- **A replay with one window is as it was**, and so is one with tabs in one window whose
  lines change the tab (rows U4 and U5). A key that turns the tab while a line waits is an
  event that moves the place and is noted like the pointer's; no row drives it.
- The hold covers every replay that goes through `replay_action_log`: the door, a typed
  `replay_action_log_run`, a script that calls it. A log given to plain `source` is not a
  replay and is not held.
- The line that stops is not carried out whatever it is, also a line that names a window
  itself.
- Without a display there are no events of a drawing area, and nothing is noted.

## Open

1. A procedure of the log that itself draws (a line `my_proc` whose body calls `xschem`):
   its commands are no lines of the file, so after the pointer moved the window they act
   in the window the pointer chose, until the next `xschem` line of the file. Not built:
   holding every command under a replay would also take the window from a procedure that
   changes it on purpose.
2. The ways a hand changes the current window that are no event of a drawing area: a click
   on a tab of the tab bar, a press on a menu or a toolbar button of another window, the
   window manager's close of the current window. They are not noted; after them the next
   line acts where the hand left the place.

## Rows

`tests/headless/test_replay_stays_in_the_window_its_lines_left_2380.tcl`:

- **U** (every arm) the note: kept only while a log is being given again, two windows
  crossed are one note, back where it began leaves none; which command is a line of a log;
  the two sentences; a replay with one window and one whose lines change the tab, as
  before.
- **S** (the session log on, a real pointer) a session of two windows typed in the Command
  window, a wire in each, the text's form, a line that waits, two wires; then that
  session's own log given again with the pointer resting over the other window: every wire
  where the session put it, in the window and in the saved file. **H** the session log
  gains no line of a window from the way back.
- **F** (a real pointer) the text's form left by Escape and by a text and Shift-Return, the
  image's chooser closed, each with the pointer over the other window's sheet; the pointer
  that comes onto the other sheet while a line waits; a click there. **X** two windows
  crossed in one wait.
- **K** while the line waits the window the hand went to is the current one.
- **C** a line of the log that names a window, and a procedure of the log that makes
  another window current, go where they say after the pointer moved.
- **N** the same lines given to `source` with no replay under way are not held. **E** the
  note ends with the replay.
- **G** the current window busy; the log's window closed while a line waited: the replay
  stops with the sentence and the status line's short one, the other sheet is as it was.
- **W** a Waveforms window (a session opened from a saved state of the library's test cell,
  nothing simulated) is the other window: the pointer comes onto it while a line waits.
