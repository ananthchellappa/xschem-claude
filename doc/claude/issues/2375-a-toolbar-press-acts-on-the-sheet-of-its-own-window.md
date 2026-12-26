# 2375 — A press on a window's toolbar, or on Netlist or Simulate in its menu bar, acts on the sheet of that window

**STAMP:** `v1 claim=fixed tree=5b01cb08e stamped=2026-12-23 fix=taken open=3`

With two windows open, a toolbar button, or `Netlist` or `Simulate` in the menu bar, acted on
the sheet of the OTHER window whenever the pointer had reached the button without crossing
this window's drawing area. Now each such press makes its own window the current one first,
and a press that cannot runs nothing and says one sentence. Suite:
`tests/headless/test_toolbar_own_window_2375.tcl` (registered, both lists).

## What a designer did and saw

The current window follows the pointer onto a drawing area. A press on a toolbar button or
on `Netlist` / `Simulate` in the menu bar ran its command in the current window, whichever
window the bar belongs to. Each of these was seen with a real pointer:

- Two windows at the same place and size (two maximized windows). `Create netlist` pressed
  in the window in front; the other window brought to the front, the pointer not moved, so
  that it rests on that window's `Create netlist`; a click. The netlist of the FIRST window's
  sheet was written again and none of the sheet in front.
- One window above the other on the screen, the pointer straight down from the upper
  window's drawing area onto the lower window's bars:
  - `Netlist` in the lower window's menu bar wrote the upper window's netlist;
  - `Delete` on the lower window's toolbar removed what was selected in the upper window;
  - `Save File` on the lower window's toolbar wrote the upper window's file and left the
    lower window's own edit unsaved, its title still carrying the unsaved mark.
- The same the other way round, onto a second window's toolbar from the main window.
- A Waveforms window current, the pointer from it straight onto the main window's toolbar:
  `Create netlist` wrote `untitled.spice`, the netlist of the Waveforms window's own empty
  sheet, and none of the sheet the main window shows.
- The status bar's SNAP and GRID entries write their value as the pointer leaves them. A
  click into one window's GRID entry with the other window still current, `60` typed, the
  pointer back onto the other window's sheet: the OTHER window's grid was 60, and the
  window whose entry showed 60 kept its old grid. A pointer that only crossed the entry
  gave the other window this window's grid.

Nothing was said at any of them. Older than the work of December 2026; issue 1720 cured the
same cause for a window's menus and its close button and listed the toolbar as left.

## Why

Every button `toolbar_add` makes ran the command it was given as it is, and the menu bar's
two command entries (`build_widgets`) ran theirs. Only the bar's cascades made their window
current first, as they are posted (`menu_window_current`). The snap and grid entries'
`<Leave>` bindings (`set_bindings`) ran `xschem set cadsnap` / `xschem set cadgrid`, which
write the current window's own setting.

## What it does now

- **A toolbar button acts on the sheet of its window.** Every button `toolbar_add` makes,
  one that an rc file adds included, first makes its own window the current one, with the
  call the cascades use (the main window: with tabs, its tab in front; a window of its own:
  that window), then runs its command. With one window alone, and for a press in the window
  that is current already, nothing changes.
- **So do `Netlist` and `Simulate` in the menu bar**, and any other command entry placed on
  a schematic window's menu bar itself.
- **A press that cannot make its window current runs nothing and says one sentence.** A
  window that is busy with a command (a form of a command waits in it, a simulation is
  waited for in the foreground) is not left, and a window is not left while a copy rides
  the pointer in it; both are the limits the menus have. Before, the press then acted on
  that other window's sheet. Now no file is written, nothing is deleted, nothing goes into
  the session log, and the sentence is whole in the Command window and short in the status
  line of the window whose bar was pressed, what was refused first and then the way out
  (until issue 2381 the way out stood first and the name last: a status line shows the head
  of a long line only, and the name lay past its end):
  - a command under way in the other window, in the Command window:
    `Save File: nothing was done. A command is under way in the other window ('sheetB.sch'), so the window of this press could not be made the current one. Let that command end there (close its dialog, or wait for it), then press again.`
    and in the status line:
    `Not done (Save File): let the command under way in the other window ('sheetB.sch') end, then press again`
  - a copy in hand in the other window:
    `Probe 2375: nothing was done. A copy is being placed in the other window ('sheetB.sch'), so the window of this press could not be made the current one. Put the copy down there, or give it up with Escape, then press again.`
    and in the status line:
    `Not done (Probe 2375): put the copy down in the other window ('sheetB.sch') or press Escape there, then press again`
  The first words are the button's own name (its tip) or the entry's label; `sheetB.sch` is
  the sheet of the window that stayed current; a Waveforms window is named `the Waveforms
  window` (seen with a real one as the other window: the sentence whole in the Command
  window and short in the status line. At rest that window is not busy and lets the press
  through, so it was marked busy by hand for the reading; no row reads this wording).
  After the other window is free the same press works.
- **The short line comes down when it has stopped being true** (the rule of issue 2174, with
  a cause of its own, `other`). It read `Not done: ...` on the pressed window's status line
  after the same press had worked, for as long as the pointer stayed on the bars. Now it
  comes down in two places. One: when no window is busy with a command and none holds a
  copy any more, with no press at all (asked in the engine where a window gives its busy
  count back: the end of a form, of a wait, of every event of a drawing area), so at the
  form's close, at the copy put down and at the copy given up with Escape. Two: when a
  press goes through on the bars of a window that is itself free (no command under way in
  it, no copy in its hand). A press on the bars of the window that IS busy, or that holds
  the copy, goes through there as before and takes no line down. How long the line stands
  until then:
  - a command under way in the other window: the line stands, as long as the command;
  - a copy in hand in the other window: the line lives for its hold (the time every held
    line of the status line has); after it the pointer's readout takes the line's place at
    the next move of the pointer along this window's bars, the copy still in hand. That is
    the status line's own way with a held line, not made here. The next press says the
    sentence again.
  A newer line is never taken down. The whole sentence stays in the Command window.
- **The snap and grid entries write into their own window.** With their window current
  they do as before. With another window current, a pointer that only crossed an entry
  writes nothing and changes no window; a value the designer typed (the entry holds the
  keyboard) is written into the entry's own window, which becomes the current one, or is
  refused with the sentence above.
- **The session log** gets no line for the switch. The line of the command that follows
  (`xschem save`, `xschem delete`, `xschem netlist -erc`, `simulate_from_button`) is the
  one it always was, and with a separate window open the log's own writer puts the
  window's line before it, as before a line of work in another window (issue 2313).

## Limits

- A MOVE in hand in the other window, or a symbol that is being placed there, does not stop
  the press (the menus have the same limit): the press acts on its own window, and the move
  or the symbol stays in hand where it was; Escape there gives it up.
- While the other window is busy, every press on this window's bars is refused, also a
  button that changes nothing (Redraw, Toggle Color Scheme) and `Run simulation` as the
  stop of this window's own running simulation (Open 2): this window cannot be made
  current until the command there has ended. With the other window free, `Run simulation`
  pressed from the other window's drawing area stops THIS window's run.
- In a main window 1000 or 1100 pixels wide the status line cut the short form near its
  end (measured on a 1920 by 1080 screen); the way out, which comes first, was whole. At
  1366 pixels and wider the short form was whole.
- The short line comes down by an event of the editor. A busy mark that code takes off by
  hand (`xschem set semaphore`, as a suite does) is seen at the next event of a drawing
  area or the next press on a free window's bars, not at once.
- With more windows than two, one press takes a line down that still has a window busy
  behind it: a tab's form waits, a new tab is brought in front beside it (the tab row's
  ` + `) and is the current one and free, and a press on the main toolbar goes through in
  the new tab. The line a refused press left in a separate window comes down then, with the
  first tab's form still up. That line had stopped being true when the new tab came in
  front (the same press in the separate window works from then on), so what goes is a line
  that was already untrue; it had stood late, not wrong.
- The third wording (neither a command nor a copy in the other window) carries no cause:
  its line stands until something else is said there.
- The short form shows a sheet's name with `(`, `)` and `/` in the place of braces and of a
  backslash (the status line's text is given to the engine in a braced word).
- With no Command window the whole sentence goes to the standard error output.
- The Waveforms window's own menu bar is not part of this. Its toolbar's buttons are made
  as every toolbar's and carry the rule; that toolbar is hidden, so nothing shows.
- The keys, the cascades (File, Edit, ...), the tab bar and the tab's menu are as they were.
- A session log with such presses was replayed, with a display and with none: it ends where
  the session ended (the same window in front, sheets, selections, unsaved marks and files).
  The lines are the ones written before, and the window's line before them is the log's
  own; a log written before this change replays as it did.

## Open

1. **The refusal when a copy is in hand in the other window.** The menus act on the window
   with the copy in that case (issue 1720); the toolbar and the two entries now refuse.
   The other choice: act on the window with the copy, as the menus do.
2. **Every press on this window's bars is refused while the other window is busy**, also a
   button that changes nothing (Redraw, Toggle Color Scheme, View results) and also `Run
   simulation` / `Simulate` as the STOP of this window's own running simulation: while the
   other window has a form up or waits, that run cannot be stopped from this window's bars.
   Before the change the same press started a run of the OTHER window's sheet (and this
   window's run went on), so nothing this window had is taken. The other choices: let the
   buttons that change nothing through in the busy window's place (which would redraw the
   other window); a stop that acts on a window without making it current (a new way).
3. **The snap and grid entries for a pointer that only crosses them**: nothing is written
   into a window that is not the current one, and that window is not made current. The
   other choice: the crossing makes the entry's window current, as a press does.

## Rows

`tests/headless/test_toolbar_own_window_2375.tcl`: N (every arm), C (one window alone),
P (a real pointer, two windows: the four roads above), S (the grid entry), R (the refusals
and the same press once the other window is free; the short line that stays while the other
window is busy and comes down after; the line that stays at a press on the busy window's
own toolbar, and at one on the toolbar of the window that holds the copy; the copy put down
and the copy given up; `Run simulation` as the stop of its own window's run, with a
stand-in command; every button the toolbar holds, read from the toolbar), K (what
stays), L (the session log, with `--logdir`), T (tabs), W (a window marked as a Waveforms
window is current; then a real one, a session opened from a saved state with nothing
simulated).
