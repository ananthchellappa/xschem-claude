# 2121 — After a run key the keyboard stays where it was, at the start of the run and at its end

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-09 fix=taken open=5`

Item G, part 1, of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of
the batch's decision page, answered by the user on 2026-12-09
(`after-a-run-key-the-keyboard-goes-to-the-log-window-and-then-to-the-waveforms-window`,
option `both`; first written down by look N of the tenth round, findings F1, F5 and F6).
Receipt: `doc/claude/left_1915_batch/receipts/R11-G-fix.md`. Suite:
`tests/headless/test_run_keyboard_stays_2121.tcl`.

## What a designer did and saw

The run key (Ctrl+Alt+Shift+R) pressed on the sheet, the pointer left where it was.

**At the start of the run.** A press that has to make the Simulation Log window (the first
run key of a session, or after that window was closed) left the keyboard on the new window:
the window manager gives a window that is newly made the keyboard, and nothing gave it back.
The keys typed next for the sheet did nothing: `Delete` with a device selected, `f`, `q`, and
the run key once more (no `a simulation is already running` in the Command window). One key
did something: Ctrl+w closed the Simulation Log window.

**At the end of the run.** The plot of every run that ended well brings the Waveforms window
forward, and the keyboard was on that window after it, first press or later. A key typed
then landed on the Waveforms window's frame and was lost for the sheet.

The keyboard did not come back by moving the pointer; a click in the sheet brought it back.
No file was changed by any of it. It has been so since the run key exists.

## What it does now

The Simulation Log window and the Waveforms window come forward as before. Only the keyboard
stays: it is given back to the widget that held it.

- **Where it was** is read at the two moments a window is brought forward: when a run starts
  (`ase::ui::run_started`, before the log window is made or put back on the screen) and when
  the plot of a finished run starts (`ase::ui::auto_plot_idle`). The sheet after the run key
  or after Tools > `Netlist and Run (ASE-L)`; the session window after its own Simulation >
  `Netlist and Run` or `Run`; a form of the session or the Command window's line, if you
  were typing there when the run ended.
- **How.** The watch the refused run key already had (`ase::ui::kbd_back`, issue 2068) now
  takes the windows the keyboard may be taken back from: for a short, bounded time it looks
  where the keyboard is, and when it finds it on the window that came forward it puts it
  back. It ends at once when the keyboard is on any other window of xschem (a box that came
  up, a window you clicked), and it never takes the keyboard from another program.
- **A window you go to keeps the keyboard; one that came up under the pointer does not.**
  While the watch still looks, the Simulation Log or the Waveforms window keeps the keyboard
  when you click in it (the pointer moved or not: a click on the plot that has just come
  up), or when you take the pointer into it from outside it. A click is a press of the
  left, middle or right button on the Simulation Log window, and a plain or Ctrl left
  press or a right press on the plot; a turn of the wheel is no click. A window that came up over
  the pointer's place never keeps the keyboard by a move of the pointer alone, by a pixel
  or by more: on a small screen the new Simulation Log window comes up over the pointer,
  a hand that leaves the mouse for the run key's chord moves it, and the keyboard still
  goes back to the sheet.
- **A temperature typed and not confirmed with Return is taken when a run is started.**
  Every door that starts a run of the session (the strip's `N&>` and `>`, Simulation >
  `Netlist and Run` and `Run`, the run key, `Run Campaign`, `Re-run Point`) takes the
  pending text of the session window's `Temp` entry first, by the entry's own rule
  (`ase::ui::temp_commit`, what leaving the field does), before the deck is written. Before,
  with the keyboard still in the entry, the deck was written with the old figure
  (`.temp 27`) and a moment later, when the new Simulation Log window took the keyboard,
  the window showed the new one (275) beside a result made at the old, with no word. A
  text the entry refuses (`27q`) is refused when the run is asked, with its line
  `ase: temperature must be numeric`, and the run is made at the figure the window then
  shows.
- **Only when a window did come forward.** A Simulation Log window that is already on the
  screen is raised and takes no keyboard: no watch. A run that fails, a run with no row
  ticked to plot, an operating point alone, and a session with Results > `Auto Plot Outputs
  After Simulation` off bring no Waveforms window forward: no watch at their end.
- **A run that ends within a moment of its start** brings both windows forward one after the
  other: the one watch takes both (a second watch beside the first would take the other's
  window for a window you chose, and stop).
- **The editor** goes where it went before: after the plot it is on the sheet the pointer
  rests in (issue 2081). With the pointer in no sheet it stays on the Waveforms window, as
  before, and the first key typed for the sheet brings it to the sheet (the rule of a key
  typed in a window, issue 1720): the key acts on the sheet.

Tried off screen in the user's form (the bench `tb_bandgap`, a run of 6 to 10 seconds; the
window manager openbox; 1366x768 and 1920x1080; the session window in view and minimized;
the pointer at rest on a part of the sheet that the Waveforms window does not cover): of 12
run keys 12 were taken, the run key pressed once more during a run was answered 4 of 4
times, and Ctrl+a typed with nothing clicked selected the sheet 24 of 24 times, during the
runs and after their ends. With the code before, at 1366x768: 0 of 6, and the second run
key was not taken at all.

## Limits

- **Which window gets the keyboard is the window manager's choice.** Everything above was
  measured off screen under the window manager openbox. On another X server the hand-over
  can come later than the watch looks (1.5 seconds after the window was brought forward,
  and 0.4 seconds after the last time the keyboard was given back), or more often than the
  three times one watch gives the keyboard back; the keyboard then stays on the window that
  came forward, as before this issue. A look on the user's own screen is owed.
- **A switch to the window that came forward by the keyboard alone** (Alt+Tab) while the
  watch still looks is undone: the keyboard goes back to where it was (three times at
  most).
- **A hand-over the watch missed stays for the run's end too.** When the keyboard is on
  the Simulation Log window at the end of the run, for whatever reason, the plot leaves it
  there: that is where it was.
- **Where the Waveforms window comes forward over the pointer, the next keys are still the
  Waveforms window's.** Between the windows of xschem the pointer decides which window a key
  acts on, whichever window has the keyboard (older, not changed: issue 1720 and the
  viewer's own key rule). A Waveforms window that is put on the screen under a pointer at
  rest becomes the editor's window, and the keys typed next are its own, as before. The
  keyboard is given back to the sheet all the same, so the keys are the sheet's where the
  pointer rests on a part of the sheet that the Waveforms window does not cover, and as soon
  as the pointer is back on the sheet. Measured off screen with a copy of the user's
  settings: the Waveforms window stands at +60+60 and covers the left and middle of the
  schematic window (683x652 on a 1366x768 screen, 960x918 on 1920x1080).
- **The plot button, Results > `Direct Plot`, Simulation > `Log`** are pressed for their
  window: it gets the keyboard as before.
- **A campaign and `Re-run Point`** make no Simulation Log window and plot nothing at their
  end: neither door is passed, nothing is changed there.
- **A run started from the session window while another window of xschem is the editor's
  current one** brings the schematic window forward first (older; the card `keep` of this
  round, issue 2122): measured, that leaves the keyboard on the schematic window's FRAME,
  where the sheet's keys do not arrive until a click (older, the same on the code before);
  at the run's end the watch gives the keyboard back to where it was, which is that frame.
- **What counts as a click on the plot** is a plain or Ctrl left press and a right press: a
  middle-button press, Shift+left, Alt+left, the wheel and the Waveforms window's bar are
  not noted, and with the pointer over the plot the keys are the plot's anyway.
- **When another program holds the keyboard at the end of a run, the plot still takes it**
  (older, not changed): the Waveforms window comes forward and is made the active window,
  and what you were typing in the other program stops arriving there. The watch does
  nothing then: it gives the keyboard back only to a window of xschem that held it.
- **Ctrl+w right after a run key is the sheet's key.** Before, a run key that made the
  Simulation Log window left the keyboard on that window, and Ctrl+w closed it. Now the
  keyboard is on the sheet, and Ctrl+w closes the bench's tab, as it always did after a
  later run key: with an unsaved edit it asks first (`Ask Save`); with nothing unsaved the
  tab is closed at once, also while its run is under way (older).
- **Text typed into the session window's `Temp` entry DURING a run is taken, or dropped,
  when the keyboard leaves the entry at the run's end** (older, not changed; the half
  typed BEFORE a run is taken at the run's start, above): the plot holds the keyboard for
  a moment, the entry reads that as "left", and a figure becomes the session's temperature
  without Return, beside a result that was not made at it; a text that is no number is put
  back with `ase: temperature must be numeric`. The keyboard itself is back in the entry
  after it.

## Open

1. A look on the user's own X server (the Windows one): after the first run key of a session
   and after the end of a run, is the next key taken by the sheet, and do the Simulation
   Log and the Waveforms window STAY in front of the schematic window? Only that screen can
   say.
2. The Waveforms window that comes forward over the pointer still gets the next keys (the
   pointer's rule between the windows of xschem); there `u` takes back a step of the
   Waveforms window's own undo list and the run key is lost. Left as it is in this round;
   whether a window that comes up under a pointer at rest should leave the editor where it
   was until the pointer moves is a rule of the editor's event entry
   (`handle_window_switching()`), older and wider than a run. Two rulings of the user's
   queue stand on the same ground (`viewer_mirror_state_keys`,
   `viewer_read_only_still_reachable`).
3. The plot of a finished run takes the keyboard from another program (older). Left as it
   is in this round; the cure would put the plot up without asking the window manager for
   the keyboard when another program holds it.
4. Ctrl+w closes a bench's tab while its ASE-L run is under way, with no question when
   nothing is unsaved (older); a later run key on the untitled sheet starts no run.
5. Text typed into the `Temp` entry DURING a run is taken or dropped when the keyboard
   leaves the entry at the run's end (older). The half typed before a run is cured here.
