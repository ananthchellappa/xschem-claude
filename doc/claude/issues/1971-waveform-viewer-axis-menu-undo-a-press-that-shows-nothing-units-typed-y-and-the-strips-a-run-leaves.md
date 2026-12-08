# 1971 — Waveform Viewer: Linear/Log of the axis menu is an undo step, a `u` that shows nothing says so, a strip drops its unit for a trace of another unit, only a typed Y range comes back, a strip the run does not fill takes the axis in view

**STAMP:** `v1 claim=fixed tree=ec5d5d852 stamped=2026-12-07 fix=taken open=10`

Five cards of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the user
on the evening of 2026-12-07 and built in its seventh round (item V). They settle Open 3, 8, 10,
13 and 14 of issue 1945 and one picture found beside it. The engine (`src/draw.c`,
`src/callback.c`) is not touched; the change is in `src/wave_viewer.tcl` and one line of
`ase::ui::auto_plot` (`src/ase_window.tcl`). Receipt:
`doc/claude/left_1915_batch/receipts/R7-V-fix.md`.

## Part A: Linear/Log of the axis menu was not taken back by `u`

**What a user did and saw.** A right click on the numbers of an axis, `Log X`: the axis turns
logarithmic. `u` did not take that back: it took the edit before it, or said there was nothing
to undo. The same choice made with the tick in Graph > `Axes...` was an undo step.

**The user's answer.** "The menu's choice is an undo step too."

**What it does now.**

- `Linear X`, `Log X`, `Linear Y` and `Log Y` of the axis menu are each one undo step. `u` gives
  back the scale and the window the axis showed (a box zoom included, still known as a zoom),
  `U` gives the choice again.
- The scale the strip has already, chosen again, is no step (as before: nothing happens).
- Under Shared X Axis the choice goes to every strip of the subwindow, as before, and is one
  step for all of them.
- The choice is now a line of the session's log, `wviewer::set_axis_scale <viewer> <strip>
  <x|y> <0|1>`, so that a log given again with Tools > `Replay action log...` has the steps the
  session had. Open 1.

## Part B: a press of `u` or `U` that showed nothing said nothing

**What a user did and saw.** After a run that plots the same traces, the first `u` takes the
step of the run's plot: the picture is the one before the press, and nothing was said. A press
of `u` or `U` with nothing at all to take said nothing in the viewer either.

**The user's answer.** "A word in the status line at a press that shows nothing. The count of
presses stays as it is."

**What it does now.** The viewer's own status line (the line at the bottom of the viewer that
reads `Plot: single`) carries a short sentence behind the plot mode, what to press first:

- the step of a plot that shows the same picture (a run's plot, the plot button's):
  `press u again: plot step, no change`, or `no more to undo: plot step, no change` when it
  was the last step;
- any other step that shows nothing new: `press u again: that step, no change`;
- `U` the same way: `press U again: plot step, no change`, `no more to redo: plot step, no change`;
- nothing to take: `u: nothing to undo`, `U: nothing to redo`.

One step has one name: the plot step is called that when `u` takes it, when `U` gives it again
and when `u` takes it once more.

"Shows nothing" is judged by what is drawn: the same strips with the same traces, scales and
units, on the same windows. A press that shows something says nothing and takes the sentence of
the press before it off. The sentence goes at the next edit that takes an undo point (a plot, a
move, a zoom step, a tick, `Add Graph`...) and at the next press of `u` or `U` that shows
something. The count of presses is as it was: the run's plot is still one step.

**The sentence never costs the pointer's readout.** With the pointer on the plot the line reads
`Plot: single    press u again: plot step, no change    x: ...    y: ...` where both fit.
Measured in the user's form on a 1366x768 screen, the viewer as it opens (683 pixels wide): the
sentence asks 416 pixels, with the readout behind it 568 to 651 (the builder's drive and the
second reader's); both are whole.

**In a viewer narrower than about 655 pixels** the two do not fit on the line together. There
the sentence shows whole at the press, while the pointer rests (the readout is blank until the
pointer moves), and it goes at the first move of the pointer on the plot, where the readout
takes the line. It shows again only while the pointer is over the canvas outside the plot area
(the corner, a strip's margin). It does NOT show again when the pointer leaves the viewer by
its menubar or goes to another window: the line is not written again there. Measured at 500
pixels and at 640 (half of a 1280 screen). Open 8.

## Part C: a phase trace moved onto a strip in dB read in dB

**What a user did and saw.** A phase trace dragged onto the strip that holds magnitudes in
`dB` read in `dB` there; a `dB` trace pasted onto the strip of the phase traces read in `deg`.
A plot onto such a strip (Direct Plot, the Calculator) always dropped the unit; a move did not.

**The user's answer.** "The strip drops its unit when a trace of another unit lands on it. As
after a plot."

**What it does now.**

- A strip that holds traces and reads in a unit (`dB`, `deg`) shows no unit behind its Y
  numbers once a trace of another unit, or of none, lands on it: by a drag of one trace or of
  several, by the command of a move typed by hand, by a paste (File > `Paste Traces`, Ctrl-V).
  Its ticks and its windows stay, as after a plot.
- A trace of the strip's own unit leaves the unit. The trace's unit is the one of the strip it
  comes from; a strip of mixed traces has none, and then the trace's own expression decides.
- **A strip reads in the unit of its traces** (the user's confirmation, after the second
  reader), at every door by which a trace leaves a strip or a strip is made from another:
  - the foreign trace **dragged or moved away** again: the strip that is left with traces of
    one unit reads in that unit again, and the strip the trace goes to reads in the trace's own
    unit (the phase trace back on its emptied strip: `dB` and `deg`, where both strips stayed
    without a unit);
  - the foreign trace **deleted** (its menu > `Delete Trace`, the Delete key): the strip reads
    in the unit of the traces that are left (`dB`, where it stayed without a unit);
  - **`Split Strip`** of the mixed strip and **`Move to Separate Strip`**: each strip reads in
    the unit of its trace (`dB`, `dB`, `deg`, where the split gave three strips without a unit).
  A strip that still holds two kinds stays without a unit. `Delete Empty Strips` moves no
  trace and the viewer has no cut, so they are not doors of this rule. It holds for a result
  of an AC analysis, where the units are, and it never takes a unit off. A `Split Strip` line
  of a log written before issue 1942 (no word) runs as it did.
- `u` gives the unit back, `U` takes it off again; the move or the paste is one step, as before.
- Strips without a unit (volts, amperes, a digital trace) have nothing to drop and are as
  before. A histogram's strip has no unit of this kind either.
- **A session log written before issue 1945** (the command of a move without its last word,
  the line of a paste without its kinds) replays as it did: the unit stays. A log written by
  the build of the sixth round (the word `kind2`) replays to the same strips and windows; the
  strip shows no unit where that build kept the stale one. Open 6.

## Part D: `u` after the first AC run put a stored Y window under the AC curves

**What a user did and saw.** On the bench `test_ac`: the transient plot; Graph > `Add Graph`,
Graph > `Delete Empty Strips` (the strip then stores the windows it shows); the transient
switched off; `Netlist and Run`: the Bode plot, fitted. `u`: the Y axis read `0.9 .. 0.92`, the
window the transient's strip had stored, and the AC curves were out of view.

**The user's answer.** "Only a Y range you typed comes back. A stored window is left out, so
the curves stay fitted."

**What it does now.**

- **Typed** is a Y range entered in Graph > `Axes...` (Y min, Y max) or given with the commands
  `wviewer::axes_apply` and `wviewer::apply_range` in the Command window or a log. The strip
  then carries a mark with the two ends typed. A range the user makes automatic again takes the
  mark off.
- **Not typed**: a window a strip stored on the way (a split, a move, a delete, `Delete Empty
  Strips`, a marker), and a zoom: a box, the wheel, a drag on the axis, and the command
  `wviewer::zoom_to`, which is the zoom's own line in a log. What a designer loses by that:
  where the analysis changed, nothing usable (the stored zoom of a Bode plot came back over a
  transient at 0.9, an empty strip); after a second run of the same analysis every stored
  window is kept by the run itself; the one place a zoom is lost is the first `u` after a run
  whose plot holds other traces than the strip had (a row unticked between two runs): that
  strip is fitted where the stored zoom came back. Open 2.
- When `u` takes back the step of a run's plot, a strip of that step whose Y range is typed
  comes back with it; a strip whose Y window is only stored keeps the Y the strip on screen has
  when it holds the same traces, and is fitted otherwise. So after the steps above `u` leaves
  the Bode plot fitted, and says in the status line that it showed nothing new (Part B).
- Every other step (an edit, a zoom, a tick) comes back as it is, its stored windows included:
  the rule is for the step of a run's plot only, as the rule for the X axis is (issue 1945).

## Part E: a strip the run does not fill stayed on the axis of the analysis before

**What a user did and saw.** With two strips added to the transient plot, one of them holding
a trace plotted by hand, the first AC run left that strip on a linear X of `1 .. 1e+12` over
the AC data. And with a second subwindow as the run's target, the strip of the first subwindow
showed the transient over a logarithmic X after the transient run.

**The user's answer.** "A strip the run does not fill takes the axis of the analysis in view.
Unless you had set its kind yourself."

**What it does now.** After a plot of a run's results, every strip that the plot did not fill,
that holds traces, and whose X axis kind is another than the plot's own for what it shows
(logarithmic for an AC result, linear for anything else) takes that kind, and the X window a
strip of that kind stores in its own subwindow; with none there its X is automatic, the whole
range of the data. **Since issue 1987** only a strip THIS plot filled gives its X window: a
plot into another subwindow copied the range typed on a strip whose kind the user set, in the
unit of the analysis before, and the strips that followed were empty.

- **At every door that plots a run's results** (the user's ruling after the second reader): the
  plot of a finished run, and the plot button (a run with Results > `Auto Plot Outputs After
  Simulation` unticked, then the button).
- **In every tab of the viewer**: with a new tab as the plot's target, the strips of the first
  tab have taken the axis when that tab is shown again.

- **Not** a strip whose Log X the user set (the mark of issue 1945: Graph > `Axes...`, the axis
  menu, the typed command), **not** an empty strip, **not** a strip of the plot's own kind.
- **Two analyses in view**: a strip is judged by the analysis its traces are drawn from. A
  trace kept on an earlier run, or picked from another loaded result, names its own data, and a
  strip of such traces keeps the axis of that analysis (a transient kept beside a Bode plot
  stays linear). A strip that holds traces of two analyses is left as it is. A trace drawn
  against its own X (a Calculator wave) has no frequency on X and stays linear.
- Its Y window, its unit and its Log Y stay as they are. Open 4.
  **Since issue 1987**: a strip that drops an X range it stored (typed or zoomed) at the follow,
  and stores no Y of its own, has its Y fitted to the curve it then shows; a Y the user typed or
  zoomed stays.
- It is part of the run's plot, not a step of its own: where the plot took an undo step (it
  replaced traces), `u` of that step keeps the kind on screen for such a strip, by the rule of
  issue 1945; where the plot took none (a new subwindow as target), `u` takes the edit before
  the run, as before. Open 5.

## Rows

`tests/headless/test_wave_axis_undo_and_follow_1971.tcl` (in both lists of
`tests/run_regression.tcl`). DU, YT, FO and SN run on both arms, on the model: a trace of
another unit onto a strip that holds traces (a move of one and of several, a paste, the older
rules of a log), the mark of a typed Y and the step of a run strip by strip, the strips a run's
plot did not fill (one analysis and two, two subwindows, the user's kind), the sentences. AM,
SL, UD, YD, FD and WK need a display: the real viewer, the axis menu's entries invoked, the
keys `u` and `U`, the status line read after a press that shows nothing, after one that shows
something, after the pointer moves and after the next edit, a drag and a paste onto a strip of
another unit, a zoomed Y a fold stored and a typed Y under a run's plot, the act on a strip
left on the other axis, and `u` until nothing changes and `U` until nothing changes against a
hand list.

Added in the second pass (after the second reader): SN1 restated (short sentences, one name
for one step), SN4 on both arms (the units after a move back, on the model: what
`wviewer::units_settle` gives for an AC result, for another analysis, for a mixed strip); with
a display SL10 to SL13 (the line read WITH THE POINTER ON THE PLOT in a viewer 683 and 500
pixels wide; `U` of a plot step and `u` of it once more under one name), UD5 (the phase trace
dragged onto the `dB` strip and dragged back, by the drag's three handlers), UD6 and UD7 (the
closing pass: the foreign trace deleted by its menu's `Delete Trace`; the mixed strip split by
Graph > `Split Strip`; `u` and `U` of each), SN5 on both arms (the same two on the model), YD4 (a Y range given
with `wviewer::apply_range`), FD3 restated (the call stands under no condition), FD4 and FD5
(a new tab as the plot's target; the user's tick there).

Rows of other suites that stated what this issue changes, brought along: TK1, UN5 and UN6 of
`test_wave_empty_strip_and_undo_1945` (a strip that holds a trace now has a rule of its own;
the "typed Y range" of those rows carries the mark), AD1 and LG6 of
`test_wave_axes_dialog_1927` (the strips they state whole carry the mark after a Y range typed),
and the list of `test_wave_grid` that classifies every rebuild (`wviewer::run_follow`).

## Limits

- **The status line is one line.** The widths are in Part B, measured in the user's form at
  1366x768. In a viewer narrower than about 420 pixels the sentence's own end is cut; what to
  press stands first. Rows SL10 to SL13 read the line with the pointer on the plot at 683 and
  at 500 pixels.
- **The sentence stands across a change of tab** in the viewer: it goes at the next edit or
  press, not at a tab switch.
- **A Y range typed before this change** (in a state saved before, in the history of a session
  that is open) carries no mark and counts as stored: after a run's step it is left out. Typed
  again, it is marked.
- **The follow is made by ASE-L's plot** (a finished run's, the plot button's). A reload of
  results in the viewer (`~`, Ctrl-R), a results file picked by hand, and a press of the plot
  button that reads no new data make no such plot and leave the strips as before.
  **Since issue 1987** a Ctrl-R, a press of the plot button with no output ticked, a results
  file typed in the viewer's own bar, a Direct Plot and a Plot Difference that bring a waveform
  to another analysis than it showed ask the same rule.
- **A run stopped by hand and a run that fails** make no plot (driven in the user's form on a
  bench whose run takes seconds: Simulation > `Stop` during the run, and the simulator ended
  from outside during the run; the session reads `Status: Error` both times): every strip is as
  it was, no undo step is taken, and `u` takes the user's last edit as before.
- **Doors not driven** (read in the code only): Results > display of a saved result, a
  campaign's point, `Re-run Point`. Open 3.
  **Driven and settled in issue 1987** (the user's answer `measure` on that card).
- **`u` in a tab after a run that landed in another tab** takes that tab's last step, and the
  strips come back on the axis of that time (logarithmic over a transient, measured in the
  user's form). It is the picture of the card "`u` and `U` across a run", which the user
  answered to leave.
- **A paste of a trace copied from a mixed strip** lands with no unit on an empty strip (the
  copy carries the unit of the strip it came from, and that strip had none).
- **A stored X window** still comes back with the step of a run on the same kind of sweep
  (issue 1945, as before); the card is about Y.
- **The Y of a strip that follows** is whatever the viewer gave it at the new data, as before:
  in the user's form the strip of a trace computed by hand from `out` showed `Y 0 .. 0.01`
  after the AC run, before and after this issue. Open 4.
- The rows drive synthetic events on a private display. The item was also driven as the user
  starts xschem (`sky130A/run.sh` on the bench `test_ac` of `sky130_tests_ase`, its transient
  switched off and on in memory; nothing was saved), on the code before and after: the receipt
  has both records side by side.

## Open

**Choices of this issue, for the user to confirm:**

1. **The axis menu's choice is a line of the session's log** from now on. The alternative: no
   line, as before; a log given again then counts one step fewer than the session at every
   such choice, and its later `u` lines take other steps.
2. **A zoom is not "typed"**, the command `wviewer::zoom_to` included (Part D says what is
   lost). The alternative: a zoom counts as the user's and comes back (then the card's picture
   returns whenever the plot before had been zoomed in Y).
3. **Doors nobody drove**: Results > display of a saved result, a campaign's point, `Re-run
   Point`. Steps for each: plot a transient, Graph >
   `Add Graph`, put a trace on the new strip by hand, then go through the door with an AC
   analysis and look at that strip's X axis, then press `u` until nothing changes. If one of
   them shows a result of another analysis without ASE-L's plot, the strips it leaves alone
   stay on the old axis there. Read in the code (`ase::ui::auto_plot`, `ase::ui::run_finished`):
   only a run that ends well plots; and the plot button with NO output ticked for plotting
   reads the result into the viewer and returns before any plot, so there no strip follows.
4. **A strip that follows keeps its Y window.** The alternative: its Y is fitted to the new
   analysis.
5. **The follow is no undo step of its own.** The alternative: one step, so that `u` gives the
   strip its old axis back even when the plot took no step.
6. **A log written by the sixth round's build** (one day, the word `kind2`) replays with the
   unit dropped where that build kept it, and with the units settled after a move back. The
   alternative: a new word for the new rules, and `kind2` kept for the rule of that day.
7. **The command `wviewer::apply_range` takes no undo step** (older, the same on the code
   before): a Y range it gives is marked typed and comes back at the plot step's `u`, but no
   `u` takes the command itself back. The alternative: one step, as Graph > `Axes...` OK is.
8. **The sentence is not timed**: it stands until the next edit or the next press that shows
   something. It is not written to the Command window. **In a narrow viewer the readout wins**
   (Part B): the sentence goes at the first move of the pointer on the plot. The alternative:
   the sentence wins there and the readout waits, or a second line.
9. **`u` of a run's step that keeps the screen's Y for a stored window** also applies when the
   run was of the same analysis as the plot before. The alternative: only when the analysis
   changed.
10. **Graph > `Axes...` OK with only Log Y ticked marks the Y the strip stored as typed** (the
    first cut's; found by the second reader): the dialog writes the Y fields it showed with the
    tick, and nobody typed a number there. A designer sees it only when a plot step's `u`
    brings that range back. The alternative: a tick alone leaves the mark as it was.
