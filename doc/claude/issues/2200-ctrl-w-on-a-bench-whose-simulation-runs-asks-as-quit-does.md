# 2200 — Ctrl+W on a bench whose simulation runs asks as Quit does

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-11 fix=taken open=4`

Item S of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `ctrl-w-closes-a-benchs-tab-while-its-run-is-under-way-with-no-question` (issue
2121, Open 4; card Defect O4 of that item), answered `ask` under the user's words of 10
December 2026: "The box that Quit shows while a simulation runs, at this door too". The
receipt is `doc/claude/left_1915_batch/receipts/R12-S-fix.md`.

## What a designer did and saw

With nothing unsaved on the bench, Ctrl+W on its sheet closed it at once, also while the
bench's ASE-L simulation was running; no box asked. The run went on to its end with its
bench gone from the editor (the sheet left was the untitled one, and the run key on it
starts no run). Since issue 2121 the key is one press away: right after a run key the
keyboard is on the sheet. File > `Quit Xschem` asks in the same state.

## What it does now

Ctrl+W on the one tab or window that holds a bench whose ASE-L run is under way puts up the
box Quit shows while a simulation runs, before anything is given up, asked or closed
(`tab_run_close_ask`, `src/xschem.tcl`; the box is `ase::ui::runquit_ask`'s):

`A simulation is running: “bench” (ASE-L window 4).`

`Let it finish: nothing is closed and the simulation goes on. Close again when it has ended; nothing closes by itself.`

`Stop it and close: the simulation is stopped first, as Simulation > Stop stops it: it writes no more results and its log closes as stopped. Then the schematic closes as it does at any other time.`

- `Let it finish` (also Return, Escape and the box's corner): the box goes, nothing is
  closed, the run goes on. A second Ctrl+W while the box is up leaves the one box.
- `Stop it and close`: the run is stopped as Simulation > Stop stops it; the last line of
  its Simulation Log reads `=== stopped: this run was ended with Stop it and close, at
  Ctrl+W ===` and the session window reads `Status: Stopped`. Then THE TAB THE KEY WAS
  PRESSED IN closes as Ctrl+W closes it at any other time, whatever tab is in front by
  then (the box holds no grab): with an unsaved edit on the sheet, made before or while
  the box was up, `Ask Save` asks first, and Cancel there leaves the tab with its edit.
- A PROPERTY FORM UP AT THE KEY (since issue 2308): a close that the form refuses is
  refused first, in the form's own line of issue 2265 (`Press OK or Cancel in the form ...
  first` for a value typed in it, `Close the form ... first` for an unsaved sheet behind
  it), and the box does not come: nothing is stopped for a close that cannot happen.
  Before, the box came first, `Stop it and close` stopped the run, and the close was then
  refused in that line. With no form up the order is as it was (the box, then `Ask Save`).
- WHICH RUN: a run of an ASE-L session whose bench this tab or window holds, on screen or
  on a level above (a bench opened through a linked folder is the same bench), WHERE NO
  OTHER TAB OR WINDOW HOLDS THAT BENCH: the close would take the bench out of the editor.
  While another tab holds it too (the bench in two tabs, or a block's tab opened beside
  the bench's tab) Ctrl+W closes this one as before; the one that is left asks. Ctrl+W on
  a tab of another sheet closes as before, whatever runs. With
  two benches running, each in its tab, the box names this bench's run alone and stops it
  alone; the other bench's run goes on.
- THE BOX FOLLOWS THE RUN: when no run the box asks about is under way any more while the
  box is up (the run ended by itself, with an error, or was stopped in its own window), the
  box goes by itself as `Let it finish` takes it away (nothing is stopped, nothing closes,
  xschem does not end), and the Command window is told once: `No simulation is running any
  more, so the question of Ctrl+W is gone; the question itself stopped nothing and closed
  nothing (to close the schematic, click its sheet and press Ctrl+W).` The same at File >
  `Quit Xschem` and at the close button that ends xschem, whose box it is too, each in its
  door's words (`... the question of File > Quit Xschem is gone; the question itself
  stopped nothing and closed nothing (File > Quit Xschem again quits).`; `... the question
  of the close button is gone; ... (the close button again closes the window).`). Before, the box
  stayed up saying that a simulation was running, with the keyboard on it and half under
  the Waveforms window the run's end had brought up, and `Stop it and close` then stopped
  nothing and closed the schematic. A run still under way keeps the box (two runs of one
  bench; two benches at Quit), and its words then name the runs that are left; a campaign
  under way keeps it too. No answer of the box changed (`ase::ui::runquit_follow`,
  `src/ase_window.tcl`).
- THE KEYBOARD AFTER THE BOX WENT BY ITSELF: when the box held the keyboard at that moment,
  the keyboard is back on the widget that held it when the box came up (the sheet, after
  Ctrl+W pressed on the sheet), although the run's end has raised the Waveforms window:
  `w` starts a wire on the sheet, and Ctrl+W, with the pointer on the sheet, closes the
  schematic. Nothing is raised. When a hand gave the keyboard to another window while the
  box was up, it stays there.
- WHERE THE BOX STANDS: at Ctrl+W it belongs to the window the key was pressed in, a window
  of its own included, and stands over it, whole on the screen; at Quit and at the close
  button it stands over the main window as before.
- THE SESSION LOG: the key writes no line when the box is answered `Let it finish`; the
  door's name typed in the Command window (`close_schematic_window`) is then written as
  `# declined: close_schematic_window`. A replay closes nothing the session kept. The close
  that follows `Stop it and close` writes what Ctrl+W's close writes at any other time
  (`xschem new_schematic destroy .x1.drw` for a tab; no line where the one sheet of the
  main window is closed, older).

## Limits

- **Only the key.** The main window's close button on a tab, the tab menu's `Close tab`
  and File > `Close schematic` close a bench's tab during its run as before, with no box
  about the run (the close button that ENDS xschem asks, as before: issue 1979).
- **A run of an ASE-L session window, and since issue 2308 a run of the Simulate button of
  the tab the key is pressed in.** A campaign and a run that no session window answers for
  are not asked about at Ctrl+W; File > `Quit Xschem` asks about each.
- **A tab one level down in the bench** is told by the same list of the tab's sheets; it
  was not driven (the fixture's bench has no block).
- **With no display** there is no box: the door closes as before.
- **A tab that was closed by another door while the box was up** is not looked for at
  `Stop it and close`: the run is stopped and nothing else closes.

- **The stop made by `Stop it and close` wrote no line of its own into the session log**
  until issue 2194 (at any door of the box). Since that issue it writes the line Simulation >
  `Stop` writes, `ase::ui::do_stop <session>`, once for each run of an ASE-L session it
  stops, before whatever the close writes (`ase::ui::runquit_answer`). A replay stops a run
  that one of the ASE-L window's run entries started; a run the run key started is not
  stopped by it at a replay (issue 2194, Limits and Open 2).
- **The narrowing.** The box comes only at the LAST holder of the bench: while another tab
  or window holds it (the bench in two tabs, a block's tab beside the bench's), Ctrl+W
  closes this one as before, with no box (Open 4).
- **Two session windows on one bench** (the same state opened twice: one run directory, so
  one run): the box names the first session window of the list that shares the run, which
  may be the one that does not read `Running`; `Stop it and close` stops the run that is
  under way. Older, Quit's box too; not changed.
- **The pointer under the Waveforms window.** The editor's keys go to the window the
  pointer is over (issue 2121's Limit): after the box went by itself the keyboard is the
  sheet's, but with the pointer over the Waveforms window Ctrl+W is the viewer's key (it
  closes a Waveforms tab when there are two, with no question; older). The sentence
  therefore says to click the sheet first.
- **A window of its own closed by another door while its box is up** (File > `Close
  schematic`, its close button): the box stays, with no window to belong to, until the run
  ends; then it goes and the sentence is said.
- **While a campaign is under way anywhere** Ctrl+W asks nothing about a bench's run (no
  run is listed then; the campaign's own box asks at Quit). Older; a box that is up already
  stays up.

## Open (the user's to decide)

1. The three other doors onto a tab's close (the close button on a tab, the tab menu's
   `Close tab`, File > `Close schematic`): the same box there, or leave them. They stand
   beside the owed ruling 2050 (what those doors ask about unsaved sheets), so nothing of
   them was built.
2. A campaign of this bench: ask at Ctrl+W as Quit does, or leave it. (A run of the
   Simulate button in this tab is asked about since issue 2308: the card of the live page,
   answered OK on 14 December 2026.)
3. Confirm the words at this door: `Then the schematic closes as it does at any other
   time.` in the box (the close button's box says `the window closes`), and `at Ctrl+W` in
   the Simulation Log's last line.
4. Confirm the narrowing: the box comes only where the close takes the bench out of the
   editor (no other tab or window holds it), and it is about this bench's run alone
   (Quit's box names and stops every run, because Quit ends them all).

## Suite

`tests/headless/test_ctrl_w_asks_while_bench_runs_2200.tcl` (both lists; without a display
rows N1 and N2). A1 to A3 the bench alone in the main window, B1 a tab of another sheet,
B2 `Stop it and close` with another tab in front, B3 an edit made while the box is up, B4
which run is a tab's, B7 the bench in two tabs (the second through a linked folder), B5 two benches
running, B6 the bench's sheet closed by another door while the box is up, C1 the close button on a tab as before,
E1 the run ends by itself under the box of Ctrl+W (and the box stays while the run is under
way), E2 the same at File > Quit Xschem, E3 two runs of one bench (one ends: the box stays
and names the one that is left), E4 two benches at Quit (one ends: the box stays), R1 a
campaign under way keeps the box, K1 the keyboard back on the sheet after the box went by
itself (`w` starts a wire, Ctrl+W closes the schematic), K2 the keyboard left in a window a
hand gave it to, P1 a window of its own (the box belongs to it), L1
and L2 the session log (they run with `--logdir`). The tip-of-the-day question is
`ctrl-w-asks-while-the-bench-runs`.
