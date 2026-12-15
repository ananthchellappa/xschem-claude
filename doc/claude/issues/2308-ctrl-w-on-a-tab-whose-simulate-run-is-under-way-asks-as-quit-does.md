# 2308 — Ctrl+W on a tab whose Simulate run is under way asks as Quit does

**STAMP:** `v1 claim=fixed tree=ee873322f stamped=2026-12-15 fix=taken open=6`

Item E of the fourth batch of the twelfth round of `doc/claude/left_1915_batch/`: the card
`look-ctrl-w-on-a-tab-whose-simulate-run-is-under-way-closes-unasked` of the live page of
decisions (issue 2200, Open 2; the look into a close during work, thing 2), chosen "the
first only: Ctrl+w on a tab whose Simulate run is under way asks with Quit's own box (`Let
it finish` keeps the tab, so the run keeps its bench and its button). The campaign is left:
the key closes nothing there." The user answered OK on the page's card on 14 December 2026.
Receipt: `doc/claude/left_1915_batch/receipts/R15-E-fix.md`; logs in
`/home/analog/gbs15/R15/E/`.

**This is about a simulator that the Simulate button runs in the background.** The shipped
first entry of the Simulate button, `Ngspice interactive`, opens a terminal window, and so
does the entry in use in a copy of the user's settings (`$terminal -e {ngspice -i "$N" -a ||
sh}`): a run in a terminal is not listed as a run (issue 1998's rule), the box of this issue
does not come there, and Ctrl+W closes that tab as before. That is not changed here, and
neither is the Simulate mark of such a run: an edit takes it off, a save forgets the run,
and the next press of Simulate opens a new terminal beside the open one. With
`Ngspice batch` picked by hand on the user's bandgap bench the simulator had ended within
2.5 seconds, before any key (the second reading, `/home/analog/gbs15/driver/verify15_E1.md`):
every box of this issue was seen with a stand-in simulator that lasts.

## What a designer did and saw

A run was started with the editor's own Simulate button, in the background. With nothing
unsaved, Ctrl+W on that sheet closed it at once; no box asked. The run went on to its end
and wrote its results, but its button was gone with the tab. Where the main window then
took another tab's sheet, File > `Quit Xschem` said `A simulation is running: “<that other
sheet>” (started with the Simulate button).` and the Simulate button was orange on that
other sheet, where a press of it would have stopped the run. Since issue 2200 the key asks
for a run of an ASE-L session window; File > `Quit Xschem` asks for both kinds.

## What it does now

Ctrl+W in the tab or window that started a Simulate run still under way puts up the box
Quit shows while a simulation runs, before anything is given up, asked or closed, in its
words for such a run:

`A simulation is running: “bench” (started with the Simulate button).`

`Let it finish: nothing is closed and the simulation goes on. Close again when it has ended; nothing closes by itself.`

`Stop it and close: the simulation is stopped first, as a second press of the Simulate button stops it: it writes no more results. Then the schematic closes as it does at any other time.`

- `Let it finish` (also Return, Escape and the box's corner): the box goes, nothing is
  closed, the run goes on and keeps its button: the Simulate button of that tab stays
  orange and a second press of it stops the run, as at any other time. What was selected
  stays selected; nothing is marked unsaved. A second Ctrl+W while the box is up leaves the
  one box.
- THE BUTTON STAYS ORANGE WHILE THE SHEET IS WORKED ON. Until this issue the mark went plain
  as soon as the sheet was edited during the run (a delete, a move), and also at a click
  that selects a device: the next press of Simulate then started a SECOND simulator, a
  press after that stopped only the second, and the first ran on, stopped by no press.
  After a save during the run the first was not listed any more (the list Ctrl+W and File
  > `Quit Xschem` ask from). Now the mark and the window's note of it
  (`tctx::<window>_simulate`) keep saying that the run is under way until it ends, through
  an edit, a click, a save and a File > `Save as` under another name, so ONE press of
  Simulate stops the ONE simulator. ONE RULE DECIDES IT: the mark, the variable and the
  run's id are kept exactly where the run is one the doors ask about
  (`simulate_run_here()` in `src/actions.c`: the window holds the run's id, the run is
  listed by the test of `simulate_runs_under_way`, and the window still shows the sheet of
  the press). A window with no run under way is as it was: an edit takes the mark of its
  last simulation off. So is a SIMULATOR IN A TERMINAL WINDOW, which is listed nowhere: an
  edit takes the mark off and a save forgets the run's id, so the next press of Simulate
  opens a NEW terminal and the open one, with the session in it, stays. It is
  `set_modify()` in `src/actions.c` and the end of `save_schematic()` in `src/save.c`,
  both behind `simulate_run_here()`.
- File > `Save as` DURING THE RUN. The window then shows its sheet under another name, and
  the note of the press (`tctx::<window>_simulate_sheet`) named the old one: the mark went
  plain, the run was listed no more, Ctrl+W closed the tab with no box and the next press
  started a second simulator beside the first. Now, where the run was this window's before
  the name changed, the note follows the new name (`save_schematic()`): the mark stays,
  Ctrl+W and File > `Quit Xschem` ask (they name the sheet by its new name), and one press
  of Simulate stops the one simulator. A Save as that failed leaves the name, the mark and
  the run as they were.
- A PROPERTY FORM UP AT THE KEY. A close that the form refuses is refused first, in the
  form's own line of issue 2265, and the box does not come: with a value typed in the form
  and nothing unsaved, `Press OK or Cancel in the form `Edit Properties` first: nothing was
  closed (Close)`; with an unsaved sheet behind the form, `Close the form `Edit Properties`
  first: nothing was closed (Close)`. Nothing is stopped for a close that cannot happen.
  Before, the box came first and `Stop it and close` ended the simulation, and then the
  close was refused in that line. The same order now holds for a run of an ASE-L session
  at this key (issue 2200's box). A form that holds nothing typed, over a sheet with
  nothing unsaved, refuses nothing: the box comes as before. With no form up the order is
  as it was: the box, then `Ask Save`.
- `Stop it and close`: the simulator is ended as a second press of the Simulate button ends
  it; the Command window is told once `Simulation of “bench” (started with the Simulate
  button) stopped: this run was ended with Stop it and close, at Ctrl+W.` Then THE TAB THE
  KEY WAS PRESSED IN closes as Ctrl+W closes it at any other time, whatever tab is in front
  by then: with an unsaved edit on the sheet, made before or while the box was up, `Ask
  Save` asks first, and Cancel there leaves the tab with its edit (the run is stopped).
- WHICH RUN: the run that THIS window's Simulate button started and that is still under
  way. It is told by the window, as the editor keeps such a run (the window's button is
  orange), not by the sheet: another tab that shows the same sheet does not change it.
  Ctrl+W on any other tab or window closes as before, whatever runs. ONLY WHILE THAT WINDOW
  STILL SHOWS THE SHEET IT SHOWED AT THE PRESS, at its top level (one level down in it
  counts): the press notes that sheet beside the run (`tctx::<window>_simulate_sheet`,
  `simulate_run_here` in `src/xschem.tcl`). A tab or window that took a closed one's place
  (Limits) shows another sheet: it is asked nothing, and its close stops nothing.
- A RUN OF ASE-L AND A RUN OF THE BUTTON on one tab are asked about in ONE box that counts
  both (`2 simulations are running: “bench” (ASE-L window 4), “bench” (started with the
  Simulate button).`) and says how each is stopped; `Stop it and close` stops both.
- THE BOX FOLLOWS THE RUN, as issue 2200 built it: when the run ends by itself while the
  box is up, the box goes as `Let it finish` takes it away, nothing closes, and the Command
  window is told once: `No simulation is running any more, so the question of Ctrl+W is
  gone; the question itself stopped nothing and closed nothing (to close the schematic,
  click its sheet and press Ctrl+W).`
- WHERE THE BOX STANDS: over the window the key was pressed in, a window of its own
  included, whole on the screen (issue 2200).
- THE SESSION LOG: the key writes no line when the box is answered `Let it finish`; the
  door's name typed in the Command window (`close_schematic_window`) is then written as `#
  declined: close_schematic_window`. After `Stop it and close` the close writes what Ctrl+W
  writes there at any other time (`xschem exit` on the one sheet of the main window).

Where it is: `tab_runs_under_way` in `src/xschem.tcl` keeps the entry of a Simulate
button's run whose window is the one in front and still shows the sheet of the press;
`close_schematic_window` asks the form's two refusals before the box (`tab_run_form_refuses`).
The box, its words and its answers are
Quit's and issue 2200's, unchanged (`ase::ui::runquit_ask`, `ase::ui::lbl_runquit_text`,
`ase::ui::runquit_answer`, `ase::ui::runquit_follow` in `src/ase_window.tcl`).

Measured on the code before (the look of 14 December 2026, two tries of two; and
`tests/headless/test_ctrl_w_asks_while_simulate_runs_2308.tcl` against the unrepaired
tree): no box, the tab closed, the simulator went on.

## Limits

- **Only the key.** File > `Close schematic`, a tab's `Close tab` and the main window's
  close button on a tab close a tab during its Simulate run as before, with no box about
  the run (row C1 for the close button). They stand beside the open question of issue 2050
  and are the user's.
- **Only a run in the background.** A run in a terminal window (a simulator command that
  starts with the `terminal` setting) is not listed and not asked about, as at Quit (issue
  1998). The shipped first entry of the Simulate button, `Ngspice interactive`, is such a
  run, and in a copy of the user's settings it is the one in use (`$terminal -e {ngspice
  -i "$N" -a || sh}`): there the key closes the tab as before, and the Simulate mark is
  as before this issue (an edit takes it off, a save forgets the run's id, the next press
  opens a new terminal; measured with a stand-in terminal program that opens no window:
  the mark, the id and both presses as on the tree before this issue; the window's note of
  the mark, `tctx::<window>_simulate`, reads the plain colour after the edit where it read
  `0` before). The box comes where a
  background command is set (Simulation > `Configure simulators and tools`). A simulator
  command set to run in the foreground holds its window busy: the key closes nothing there,
  as every key (driven at the second reading with the stand-in: the run is listed, the key
  gives no box and closes nothing, before and after this issue).
- **A campaign is left as it was.** While a point of a campaign of this bench runs, the key
  closes nothing and says nothing (the window is busy; the look of 14 December). While a
  campaign is under way anywhere, no run is listed (`ase::ui::runs_under_way`), so the key
  asks nothing about a Simulate run either; File > `Quit Xschem` then shows the campaign's
  box. Read in the code, not driven.
- **Only the tab that started the run: the run does not follow its sheet.** A Simulate run
  is kept by the PLACE of its window. Measured (probe `p_first_tab.tcl`, the run started in
  a second tab): Ctrl+W on the main window's FIRST tab, on another sheet, is not asked
  about; that tab closes and the main window takes the run's sheet into the first tab. The
  run goes on, but is still kept under the closed tab's place: the Simulate button is not
  orange on the run's sheet, File > `Quit Xschem` says `A simulation is running.` with no
  name, and Ctrl+W on the run's sheet now closes it with NO box. A new tab made afterwards
  takes the old place (the same with windows of their own: the main window's sheet closed,
  a new window made). It shows another sheet than the one of the press, so Ctrl+W there is
  not asked about the run and stops nothing (rows B7 and B8), and an edit there takes the
  plain mark as in any window with no run; File > `Quit Xschem` still lists the run under
  that place and names the sheet the place shows now, as before. Where the new tab shows the SAME sheet as the press did (the bench opened
  again there), it is asked as the tab that started the run. That the run's own sheet
  closes with no box is older than this issue (the place of a run is issue 1998's rule and
  the tab swap's); not built. Open 2.
- **The mark is kept for the sheet of the press: another file loaded into the window.**
  Measured with a stand-in simulator, the same before and after this issue: after another
  file is loaded into the window during the run (`xschem load`) the mark is plain, the id
  is kept and the run is listed under the name the window shows now; no run is this tab's,
  so Ctrl+W there closes the tab with no box, and File > `Quit Xschem` asks about the run
  under the name the window shows. With the bench loaded again while the run is still
  under way the run is this tab's again (the key asks), but the mark stays plain, and one
  press of Simulate starts a second simulator beside the first. Nothing puts the mark back
  when the window shows the sheet of the press again. Not built. File > `Save as` in such
  a window (the run was not this window's before the name changed) is as before too: the
  mark plain, the run's id forgotten.
- **With no display** there is no box: the door closes as before (row N2).
- **The stop made by `Stop it and close` writes no line of its own into the session log**
  for a run of the Simulate button (as at Quit). A replay of the log starts no simulation
  and stops none (issue 2298), so its close closes the same tab. The log's lines are read by
  rows L1 to L3. Given again in a fresh xschem, the log of one session in the user's form
  (Simulate, Ctrl+W and Return, Ctrl+W and `Stop it and close` on the one sheet; its lines:
  `simulate_from_button`, `xschem exit`) said `# replay: the simulation was not started: a
  replay starts no simulation. Press Simulate in the menu bar to run it.` and ended on the
  untitled sheet, as the session did. Two tabs were not given again.
- **Where it was driven.** The rows run on a two-sheet fixture with a stand-in simulator, in
  the tabbed interface and with a window of its own, at 1920x1080 under openbox. In the
  user's form (the start line's rc, a copy of the user's settings, a copy of the bandgap
  bench; 1366x768 and 1920x1080 under openbox; a background stand-in command set by the
  probe; a click on the sheet, then the key): the box came whole on the screen over the
  main window, above the Library Manager and the Command window, with the keyboard on `Let
  it finish`; Return took it away and the keyboard was back on the sheet; Ctrl+W again and
  `Stop it and close` ended the simulator and closed the sheet. Not driven there: a real
  simulator, a second tab, a window of its own, an ASE-L session window beside it. The
  bench's own netlist gives a real simulator nothing that lasts (the first paragraph). Two
  benches of the tree were tried for the look, with the entry `Ngspice batch` picked in
  Simulation > `Configure simulators and tools`, then `Netlist` and `Simulate`, real clicks
  at 1366x768: `xschem_library/examples/classD_amp.sch` in the user's start (its symbols
  are not found there; the mark was green within 2.5 seconds) and
  `xschem_library/ngspice/led_driver.sch` in a plain start (the netlist was written, and
  the simulator had ended within 2.5 seconds with its results file written). No box came
  at either. So the look of this issue still needs a simulation that lasts.
  With real keys in the user's form and the stand-in: the sheet edited during the run (a
  click on `V1` and the Delete key at 1920x1080; a click on the sheet at 1366x768) keeps
  the button orange, and one click on Simulate then stops the one simulator. With the form
  of `V1` up and a value typed (1920x1080 and 1366x768), a click on the main window's title
  bar (it gives the keyboard to the main window and changes no selection), the pointer
  moved onto the sheet and Ctrl+W: no box, the form's line in the form and in the status
  line, the run untouched; with the form gone, the box first (at 1920x1080 also with the
  sheet unsaved: nothing is asked about the sheet before the box). Typed straight from the
  form's field, with no click between, the key goes to the field and nothing is said. A
  click on an empty place of the sheet
  before the key makes the form ask its own question first (`Apply your changes to ...
  before switching?`), as it does with no run.

## Open (the user's to decide)

1. Confirm that the run is told by the window alone: with the same sheet in two tabs,
   Ctrl+W on the tab that started the Simulate run asks (its button would go), where issue
   2200 does not ask about an ASE-L run while another tab holds the bench. The other
   option: no box while another tab shows the same sheet.
2. The first tab closed while the Simulate run is of another tab (Limits): after it the
   run's sheet closes with no box. `move` the run with the sheet the main window takes (in
   the tab swap, for every door that closes the first tab; C and Tcl); `ask` at Ctrl+W on
   the first tab while any Simulate run is under way in another tab; `leave` (built).
3. A Simulate run while a campaign is under way elsewhere is not asked about at Ctrl+W
   (Limits): the card's own second and third options; `leave` (built).
4. Confirm the order with a property form up: the form's refusal first and no box, for a
   run of the Simulate button and for a run of an ASE-L session at this key. The other
   option: the box first, as before (its `Stop it and close` then ends a simulation for a
   close the form refuses).
5. Confirm that a tab or window that took a closed one's place is not asked about the run
   of the sheet that stood there. "The sheet of the press" is told by the sheet the window
   shows at its TOP level, so one level down in the bench the key still asks; the other
   option: the sheet on screen, so that a way down during the run ends the asking.
6. Confirm that the Simulate button stays orange through an edit, a click and a SAVE made
   during the run (File > `Save` and File > `Save as`), and that a save no longer forgets
   the run. The save was not on the second reading's list; it is built with the edit
   because it ended in the same state (a second simulator at the next press, the first
   asked about at no door). The other option: the edit and the click alone, and a Limit
   for the save. This holds for a simulator in the background alone: for a simulator in a
   terminal window the mark, an edit and a save are as before this issue.

## Suite

`tests/headless/test_ctrl_w_asks_while_simulate_runs_2308.tcl` (both lists; without a
display rows N1 to N3). A1 to A4 the bench alone in the main window (the box, `Let it
finish`, a second press of Simulate one press further, `Stop it and close`), B1 a tab of
another sheet, B4 which run is a tab's, B2 the run's tab closes with another tab in front,
B3 an edit made while the box is up, B6 the same sheet in two tabs, B7 and B8 a tab and a
window that took a closed one's place, B5 a run of ASE-L and a run of the button in one
box, A5 a wire in hand, A6 Delete, `u` and the redo after the box, M1 to M4 the sheet worked
on during the run (the Delete key, a move, a click on a device, a save: the mark stays,
one press stops the one simulator, none is left alive), M5 a simulator in a terminal
window as it always was, with a stand-in terminal program (an edit takes the mark off, a
save forgets the id, each next press opens a new terminal and the first stays), M6 a
window with no run as it was, M7 File > `Save as` during the run (the run kept; a Save as
that failed), M8 the press after the run's end on a sheet edited during the run (one
simulator, as it always was), F1 to F4 a property
form up at the key (a Simulate run and a run of ASE-L; a typed value and an unsaved sheet
behind the form), F5 and F6 the orders that stay, C1 the close button on a tab as before,
E1 the run ends by itself under the box, P1 a window of its own, L1 to L3 the session log
(they run with `--logdir`), Z1 the end. The tip-of-the-day questions are
`ctrl-w-asks-while-simulate-runs` and `simulate-mark-stays-while-sheet-is-edited`.
