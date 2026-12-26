# 2377 — What follows a Simulate runs in the window that asked, or is not run and says so

**STAMP:** `v1 claim=fixed tree=5c4b0a0c4 stamped=2026-12-26 fix=taken open=4`

Commands handed to Simulate to follow it (`simulate_from_button { ... }`, the form
`src/xschemrc` shows: read the results, redraw) were carried out in whatever window was
current when the simulator ended. Now they are carried out in the window that started the
simulation; where that window is closed, shows another sheet, or cannot be reached, they
are not run and one sentence says so. Suite:
`tests/headless/test_simulate_callback_in_its_own_window_2377.tcl` (registered, both lists).

## What a designer did and saw

`simulate <commands>`, `simulate_from_button <commands>` and `xschem simulate <name of a
proc>` take commands of your own that run when the simulator has ended. `src/xschemrc` shows
the use: start the simulation in the background and, at its end, show the simulator's text,
read the results and redraw.

With two windows (or two tabs), Simulate pressed in one and the pointer in the other when
the simulator ended:

- the results were read into the OTHER sheet (its graphs and annotations then showed another
  circuit's figures; the sheet that was simulated showed none);
- commands that write a netlist wrote the other sheet's netlist, under the other sheet's
  name;
- with the window of the press closed meanwhile, the commands ran on whatever sheet was
  left;
- with another sheet loaded into the window meanwhile, they ran on that sheet.

Nothing was said. The plain Simulate button hands on no commands and was not hit; a run of
ASE-L does not come this way.

## What it does now

- **The commands run in the window that asked**, on its sheet, with the settings that
  window keeps for itself (its netlist folder, its netlist format, its flat-netlist
  switch). Afterwards the window you were in is the current one again, with its own
  settings. With tabs, the tab that was in front is in front again, the key of the tab
  before still goes to the tab it went to, and the Command window gets no line of a window
  that became the active one. A copy or a move that rides the pointer in the window you
  are in still rides it afterwards.
- **Still the sheet of the press.** The window must still show, at its top level, the sheet
  it showed when Simulate was pressed. One level down in that sheet counts (the commands
  then run at the level the window is at, as before), and so does the same sheet after a
  File > `Save as` that worked while the simulator ran.
- **Not run, and one sentence** where the window of the press is closed, shows another
  sheet, where the window that is current is in the middle of a command (a form of it is
  open, it waits for its own simulator) and so cannot be left, and where the window of the
  press is itself in the middle of a command while another window is current. The sentence
  is whole in the Command window (on stderr where there is none) and short in the status
  line of the window you are in:

  > Simulate: the simulation of 'sheetB.sch' has ended, and the commands that were to follow it were not run: the window that started it is closed. Open 'sheetB.sch' again, then press Simulate there once more, or give there by hand the commands that were to follow (for its results: Waves > Load first analysis found).

  > Simulate: the simulation of 'sheetA.sch' has ended, and the commands that were to follow it were not run: the window that started it shows another sheet now ('sheetC.sch'). Bring 'sheetA.sch' back into a window, then press Simulate there once more, or give there by hand the commands that were to follow (for its results: Waves > Load first analysis found).

  > Simulate: the simulation of 'sheetA.sch' has ended, and the commands that were to follow it were not run: a command is under way in the window in front ('sheetB.sch'), so the window that started the simulation could not be made the current one. Let that command end (close its dialog, or wait for it), then go to the window of 'sheetA.sch' and press Simulate there once more, or give there by hand the commands that were to follow (for its results: Waves > Load first analysis found).

  > Simulate: the simulation of 'sheetA.sch' has ended, and the commands that were to follow it were not run: a command is under way in the window that started it. Let that command end (close its dialog, or wait for it), then go to the window of 'sheetA.sch' and press Simulate there once more, or give there by hand the commands that were to follow (for its results: Waves > Load first analysis found).

  The status line reads `Simulate: the commands that were to follow the simulation of
  'sheetB.sch' were not run; see the Command window`. In Cadence mode the words in brackets
  are left out: the Waves entries are turned off there. A Waveforms window in front that is
  in the middle of a command is named as `the Waveforms window`.
- **With the window of the press current, everything is as it was**: the commands run in
  it, also while a form of that window is open, and while it waits for a simulator in the
  foreground. What the commands raise is raised as before.
- **A `return` in the commands ends the commands.** Before, it also cut the run's end
  short: the run's record stayed, and a window that waited for a simulator in the
  foreground went on waiting.
- **A simulator in the foreground** whose window is not the current one when it ends (a tab
  or a window was made while the window waited): the commands run in the window that
  waited, and the window you are in is the current one again.
- **The Simulate mark** of the window that asked, and the relay of the simulator's own
  lines, are as before.
- **The session log** gets no line of the visit to the window that asked or of the way
  back. A line the commands themselves write (a netlist) stands, with separate windows,
  behind the line of the window they ran in, so the log given again writes the same
  sheet's netlist.
- **For a script:** `xschem get semaphore <window>` answers the count of that tab or window
  without making it current (`-1` for a name that is not open). A window in the middle of
  a command cannot be left again, so a visit asks first.

## How

`simulate` hands `execute` the step for the run's end. The caller's commands in it are now
the call `simulate_callback_own <window> <sheet> <press> <mark> <commands>`, made by
`simulate_callback_step`; `simulate_callback_back` is the way back and
`simulate_callback_not_run` the sentence (all in `src/xschem.tcl`). The window is made
current with `xschem new_schematic switch <window> {} 0`, which draws nothing and writes no
line, and the answer is read from `xschem get current_win_path`. The rule sits where
`simulate` composes the step, not in `execute_fileevent`: the one other caller that hands
`execute` a step is a run of ASE-L (`ase::run_deck`: `ase::run_done`), which carries its
session and finds its design's window itself.

## Limits

- **A way down in the window of the press** is still that window's sheet: the commands run
  one level down, as they did before this issue. Commands that write a netlist then write
  the netlist of the level the window is at.
- **Without a display** a File > `Save as` during the run reads as another sheet (the
  window keeps no note of the press there): the commands are not run and the sentence says
  so.
- **A simulator in a terminal window** with commands to follow, and a File > `Save as`
  during its run: the note of the press does not follow the new name there (issue 2308's
  rule for such a simulator), so the commands are not run and the sentence says so.
- **A window at the place of a closed one.** Windows are named by their place. Where the
  window of the press was closed and another one was opened at its place, the commands
  run there only if it shows the sheet of the press; else the sentence says the window
  "shows another sheet now". A Waveforms window at that place is not taken for the window
  of the press: the sentence says the window is closed.
- **Commands that make a third window current themselves** (they open a window) leave that
  window current, as they did before with one window alone.
- **Commands that wait** (a box of their own) while the pointer goes into another window:
  the window the pointer went to stays the current one.
- **With tabs alone (no window of its own), a line the commands themselves write into the
  session log has no line of its tab before it**, so the log given again carries that line
  out in the tab the log has in front. Measured with commands that select (`xschem
  select_all`), asked in the first tab, the second tab clicked before the end: the session
  selects in the first tab, the log given again in the second. Reading results writes no
  line, and a netlist's line is not carried out by a log given again (issue 2298), so the
  form `src/xschemrc` shows is not met by this. The session itself is right. A tab's line
  is written at a click on a tab (issue 2171); a visit made by the program writes none.
- **Commands that raise** leave the run's record behind (`execute(pipe,<id>)`), as they
  did before this issue; with a simulator in the foreground its window then goes on
  waiting and stays busy, as it did (Open 4).

## Open (the user's to decide)

1. **A way down counts as the sheet of the press** (built: the rule of issue 2308's
   `simulate_run_here`, so that one window alone is as it was). The other way: the
   commands are not run at any level but the top one, with the sentence.
2. **The window of the press current and in the middle of a command** (a form of it is
   open when the simulator ends): the commands run, as before. The other way: not run
   there either, with the sentence.
3. **The session log with tabs alone** (the Limit above): a tab's line written before the
   commands' own first line, which is a line of the log's writer for a visit made by the
   program (issue 2313, Open 3; issue 2232's open points).
4. **Commands that raise, with a simulator in the foreground** (older, the Limit above):
   the window goes on waiting. A cure, not built: the run's end is carried out to its end
   (`execute_fileevent`, the end of every run, ASE-L's too) and what the commands raised is
   raised after it.

## Tests

`tests/headless/test_simulate_callback_in_its_own_window_2377.tcl`, on three arms
(`--nogui`, the display, `--logdir`). The simulator is a stand-in that lasts while a file
is there; a real pointer walks into the other window in row `A1`. Seen red on the code
before the change: `doc/claude/left_1915_batch/receipts/R15-B10c-fix.md`.
