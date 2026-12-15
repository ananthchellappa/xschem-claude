# 2273 — Waveform Viewer: a box, a wheel step or a pan in a strip that never held a waveform acts through the first strip that holds one

**STAMP:** `v1 claim=fixed tree=971122bfe stamped=2026-12-14 fix=taken open=9`

Item I of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the decision `box-in-a-strip-with-no-waveform` of the live page of decisions (taken by the
driver on 12 December 2026 under the user's words of 11 December, "keep following your
recommendation on any decision point"; the user can still overrule it): "a box, a wheel
step or a pan in a strip with no waveform acts through the first strip that holds one".
First written down as Open 3 and a Limit of issue 2221. Receipt:
`doc/claude/left_1915_batch/receipts/R14-I-fix.md`. Suite:
`tests/headless/test_wave_bare_strip_gesture_2273.tcl`.

## What a designer did and saw

A transient of 10 ns in the Waveforms window on two strips. Graph > `Add Graph` makes a
third strip: it holds no waveform yet and its X axis reads 0 to 10u, the window of an
empty strip. With the pointer in that strip:

- **A zoom box dragged with the right button** was read on the empty strip's own 0 to
  10u and sent to every strip: the two waveforms went off the run, onto microseconds
  (row `I2273-1`, seen red: neither strip was inside the run). `u` brought the picture
  back.
- **A drag with the middle button** put every strip on the empty strip's window, moved
  by the drag: off the run too (row `I2273-2`).
- **A Ctrl-wheel notch** zoomed the two waveforms about a time read on the empty strip's
  scale, not about the time under the pointer; a Shift-wheel notch moved them rightly
  and left the empty strip on its own window; with a Log X strip in the sub-window the
  keys Left and Right stepped each strip by itself and the Log X strip parted from the
  linear ones (rows `I2273-3`).
- One half was new with the second batch (issue 2221): with Graph > `Shared X Axis`
  ticked, a strip added after a delete used to come up on the first strip's window, and
  a box in it landed in the run by that accident; since issue 2221 it came up on 0 to
  10u and the box went off the run (row `I2273-5`).

**Why.** The engine works a box and a pan out for the strip under the pointer, on that
strip's X window (`waves_callback()` in `src/callback.c`), and the viewer's wheel reads
the time under the pointer on the pointed strip (`wviewer::wheel_zoom`). A strip that
never held a waveform shows a window that has nothing to do with the run.

## What it does now

**A right-button box, a middle-button pan, a wheel notch (Ctrl, Ctrl-Shift, Shift) and
the keys Left and Right made in a strip that never held a waveform act through the first
strip of its sub-window that holds one.** The pointer's place is read on that strip's
span and in that strip's own scale, the strips move as the same gesture in that strip
moves them, and the strip the pointer is in is put on the same span (in its own scale).

- **The first strip that holds a waveform on Log X**: a box or a pan in the empty strip
  is worked out in decades, as the wheel steps that strip: a share of the strip's width
  is the same share of the acting strip's decades. On a frequency sweep of twelve
  decades a box over 30% to 60% of the empty strip lands where the same box drawn ON the
  first strip lands, some kilohertz to some ten megahertz; six drags out and six back
  end where they began; a linear waveform strip that showed the Log X strip's span goes
  with it (rows `I2273-8`, Shared X off and ticked). A middle-button drag reaches
  the engine as a drag in the acting strip itself: the press, the motions and the
  release are given to it with their Y moved into that strip (`wviewer::x_pan_through`,
  asked by `wviewer::btn2_filter`), so the engine works the drag on that strip's own
  rect, and the empty strip is handed the window at every motion on its own linear axis.
  The box and the drag over the X numbers the engine works out in one call at the
  release: for that one call the empty strip's rect carries the acting strip's window
  and scale (`wviewer::x_gesture_begin`), and it has its own scale back, on the span the
  acting strip landed on, before anything else runs (`wviewer::x_gesture_end`).
- **Whatever is done while the middle button is down in such a strip** (a notch of the
  wheel that is being held, plain, with Shift or with Ctrl; the key Right; the reload a
  run's end makes; a rebuild of the strips) finds every strip on its own window: no
  rect carries another strip's figures during the drag. The result is the one the same
  hand ON the acting strip gives; the view taken then, the undo step a notch stores and
  the session log's line hold each strip's own window; `u`, a box, a drag and `f`
  afterwards do what they do after the same drag on the acting strip (rows `I2273-12`,
  red before: the linear waveform strip went to minus nine seconds, the acting strip's
  powers read as seconds, and `u` left the empty strip there). While the button is down
  the strip is still told as one that never held a waveform, whatever window the drag
  has handed it so far (`wviewer::x_wins_told`): the note of that window is written at
  the release, as before.
- **A press in such a strip whose release never comes** (a box that comes up under the
  pointer takes it) leaves nothing to put back: a notch, a key, `f`, Shared X ticked,
  a middle-button drag or a right-button box after it give what they give after the same
  pixels let go; a waveform plotted INTO the strip and a drag in it give what they give
  after the same press on the acting strip; and a press let go where it was afterwards
  writes no line (rows `I2273-13` and the last row of `I2273-8`, red before).
  The drag itself is let go at the next press that shows the button is up, a press of
  the middle button or a press of the right button whose state does not hold the middle
  one (`wviewer::mmb_lost`): the engine is handed the release it did not get, so the
  next drag begins at its own press and a box is read as drawn, and the gesture is
  closed with no line of the session log, as such a drag had none before (a pan is no
  step of the history).
- **Which strip is one that never held a waveform**: it holds no waveform, carries
  neither mark of an emptied strip, and its X window is a new strip's own (0 to 10u on a
  linear X) or the window a box, a pan, a drag over the X numbers, a notch, a key, a Fit
  or a replayed line left it on (the note `xacted` of its model strip, written by
  `wviewer::x_acted_keep` at those doors with no step of the history). So the strip
  stays one through a notch made on another strip, through what a gesture on another
  strip hands it, and through `u` and `U` (rows `I2273-8`).
- **A strip with no waveform whose X window was typed in Graph > `Axes...`** acts by its
  own labels, as before this issue: a box, a pan, a Ctrl-wheel notch and the key Right
  in it (rows `I2273-10`, green on the code before).
- **A strip with no waveform that a saved state brings with neither mark nor note, on a
  window that is not a new strip's own** (a strip emptied before the mark of an emptied
  strip existed) is as before this issue for every gesture in it and for what it is
  handed (rows `I2273-9`, green on the code before; the same through a state file with
  the mark taken out of its text, by the probe the receipt names).
- **A left-button drag over the X numbers of such a strip** is read on the strip it acts
  through (row `I2273-11`, red on the code before: every waveform was sent to
  microseconds).
- **A zoom step that names no strip** (View > `Zoom In` / `Zoom Out` with no strip
  pointed) whose target strip never held a waveform is made through the first strip
  that holds one (row `I2273-11`, Shared X off and ticked, red on the code before).
- **The FIRST strip of the sub-window one that never held a waveform** takes the
  stepping strip's window at a notch or a key made on another strip with Shared X off
  too, so that Shared X ticked afterwards hands every strip a window on the run (row
  `I2273-11`, red on the code before).

- **The box**: the strips with waveforms land where the same box drawn at the same
  pixels of the first strip lands (rows `I2273-1`, to a hundred-thousandth of the span). One `u` gives
  every strip back, the empty strip on the window it showed; `U` gives the box again.
- **The pan**: the strips move as the same drag in the first strip moves them (row
  `I2273-2`). A pan is no undo step, as before. A press let go where it was moves
  nothing, the empty strip included.
- **The wheel and the keys**: the first strip with a waveform steps; where the
  sub-window holds two scales the strips on its span are handed its window (issue
  2187), and the empty strip always is. One `u` after a Ctrl-wheel notch gives every
  strip back (rows `I2273-3`).
- **The zoom keys `Z` and Ctrl-z and View > `Zoom In` / `Zoom Out`** are the Ctrl-wheel's
  step by another door (one function, `wviewer::wheel_zoom`) and follow.
- **Shared X ticked, a strip added after a delete**: a box in it lands where the same box
  in the first strip lands (row `I2273-5`). The strip itself still comes up on 0 to 10u,
  as a strip added with no delete before it does.
- **Shared X ticked and the FIRST strip of the sub-window one that never held a
  waveform** (strips added below it and plotted into): the rebuild under Shared X hands
  the first strip's window to every strip, so a wheel notch or an arrow key ANYWHERE in
  the sub-window used to hand every strip the first strip's own step, made on 0 to 10u:
  the waveforms went to microseconds (rows `I2273-7`, seen red; measured before and
  after with the probe the receipt names). Now the first strip takes the window of the
  strip that steps (`wviewer::x_bares`), and every strip stays on the run. A notch or a
  box IN that first strip acts through the first strip that holds a waveform, as in
  every other place (rows `I2273-7`).
- **A strip a delete or a move EMPTIED is as it was**: it goes on showing what it showed,
  and a box, a pan or a notch in it is read by its own labels and handed to every strip
  (row `I2273-4`). It is told from a strip that never held a waveform by the mark the
  delete leaves in the model (`yemptied`, issue 2279) or the note of its X (`xemptied`,
  issue 2271).
- **A strip that never held a waveform alone in its sub-window** (no strip there holds
  one) is its own: a gesture in it is as before (row `I2273-6`).
- **The session log**: a box writes `wviewer::zoom_to`, a pan `wviewer::zoom_to ... pan`,
  a notch `wviewer::zoom_step` and a key `wviewer::pan_x`, as before; the windows named
  are the ones the strips ended on, the empty strip's too, and the lines given again on
  a viewer built the same way end on the session's windows (row `I2273-L`, on the arm
  with the session log on).
- **Graphs embedded in a schematic's sheet are as before**: a box or a pan in a graph
  that holds no wave is read on that graph's own window and handed to the graphs that
  share its X (rows `I2273-S`). The engine's code for a sheet is not changed.

Code: `wviewer::x_acting` (which strip a gesture acts through), `wviewer::x_gesture_begin`
and `wviewer::x_gesture_end` (the engine's box and pan: the strip is put on the acting
strip's span on its rect before the engine works the gesture out, and put back when the
gesture moved no other strip), asked by `wviewer::btn2_filter` and `wviewer::btn3_filter`;
`wviewer::wheel_zoom`, `wviewer::pan_x` and `wviewer::x_bares` (the wheel and the keys) in
`src/wave_viewer.tcl`; `wviewer::x_new_window`, `wviewer::x_wins`, `wviewer::x_wins_told`, `wviewer::x_wins_if`,
`wviewer::x_covered`, `wviewer::x_acted_note` and `wviewer::x_acted_keep` (which strip is
one that never held a waveform, and the note that keeps it one); `wviewer::x_pan_through`
(the middle-button drag given to the engine in the acting strip); `wviewer::mmb_lost` (a
drag whose release never came);
`wviewer::strip_drag_release` (the drag over the X numbers), `wviewer::fit` and
`wviewer::zoom_to` (the note after a Fit and a replayed line).

## Limits

- **The pointer's pixels are read through the acting strip's WINDOW on the pointed
  strip's own plot box.** The strips of a sub-window have one width, so the two agree;
  a strip whose plot box began at another pixel (a digital strip's legend to the left)
  would read a little off. Not measured.
- **A typed X is told by the window alone**: nothing marks a typed X. A strip that
  never held a waveform whose X was typed acts by its own labels from then on, also
  after a gesture in it moved the typed window; it is a never-held strip again only on
  0 to 10u. A window typed with the very numbers the strip shows is not seen as typed.
- **A window that reaches such a strip by a road other than the doors named above** (a
  typed `wviewer::apply_range`, a state file with no note, anything else that writes its
  rect) makes it a strip that acts by its own labels. Not driven beyond the rows named.
- **The note `xacted` goes into a saved state with the model** (the state's writer is not
  changed): a state saved from here on brings such a strip back as one that never held
  a waveform; a state saved before has no note.
- **`u` of the plot that gave a strip its first waveform** leaves a strip with no
  waveform and no mark on the window it showed: it acts by its own labels unless that
  window is 0 to 10u. By the code, not driven.
- **With Shared X off and the pointer on a strip that holds a waveform, a wheel notch
  steps an empty strip that is not the first of its sub-window by itself on its own
  window**, as before (issue 2187, rows `K2187-13`); it stays a strip that never held a
  waveform. A box or a pan there hands it the window, as before (issue 2274, rows
  `J2274-7`).
- **A middle-button drag that begins LEFT of the plot of such a strip, over its Y axis,**
  is the strip's own, as before: it moves that strip's Y, and the strip's rect is its
  own for the whole drag (rows `I2273-12`: its window and scale read with the button
  down, a Ctrl-wheel notch during it, `u`, a box after it). A drag that begins above or
  below its plot is given to the engine as far above or below the acting strip's plot.
- **A middle-button drag never makes a twin** (`wviewer::x_gesture_begin`, by the
  button): where the drag is not given to the engine in the acting strip it is the
  pointed strip's own. So with the acting strip NOT IN VIEW (no door of the viewer
  scrolls the strips; from the test's side, the sheet moved until the first strip is
  above the window) a pan in the empty strip is read on that strip's own window, as on
  the code before, while a box and a wheel notch there act through the acting strip.
- **The Y of such a drag is moved into the acting strip for the engine alone**: what the
  engine draws at the pointer while the button is down it draws in that strip, and a
  plain wheel notch made while the button is down steps the Y of the acting strip, as
  the same notch with the button down ON that strip does (before, the empty strip's own
  Y). The picture during a drag is not this issue's.
- **A digital strip that never held a waveform** has no plot box the viewer can ask the
  engine for: a press in its left half is taken for one over its Y axis and is the
  strip's own drag. By the code, not driven.
- **The box and the drag over the X numbers**: an error out of the engine's call at the
  release is held until the empty strip has its own scale back and the gesture is
  closed, and is passed on then (rows `I2273-14`). Only if the viewer's window refuses
  the very write that gives the strip its scale back does the strip stay on the acting
  strip's window and scale: a notch, a key, a view or `u` made then reads those figures,
  until the next gesture of the engine is opened in the window (a middle-button press,
  the release of a box or of a drag over the X numbers), which puts the strip back. By
  the code, not driven.
- **The box keeps the strip of its press by its place in the list of strips**, as the
  engine does: a strip that arrives or a resize between the press and the release
  leaves the box the one the same hand on the acting strip gives (rows `I2273-14`). If
  the number of strips FELL between the two, the box is given up: nothing is zoomed,
  nothing is opened. A strip that is put in ABOVE the pressed strip moves it to another
  place: the box is then the engine's for the strip that stands in the old place, as
  before. By the code, not driven.
- **A press whose release never comes**: what it moved is in no line of the session
  log, as before. Until the next press of the middle or the
  right button the engine's own drag stays open, as on every strip before this issue.
  Events sent by a real pointer were not driven.
- **The right button under a held middle button.** While a middle-button drag in the
  empty strip is under way as a drag in the acting strip, a press of the right button
  that comes under it, and the release of that press, are taken by the viewer: nothing
  moves, no step is stored, no menu comes up, and the drag goes on (row `I2273-14`;
  before these issues the click moved no Y either). A right-button box that was under
  way BEFORE the middle button went down is the engine's to its end, as its press was:
  it is worked out at the right button's release, with one step (row `I2273-14`). The
  same chord ON a strip that holds a waveform, or under a drag that is the empty strip's
  own, is the engine's and the viewer's as before: no Y moves and no step is stored, the
  strip's menu is asked for under the held button, and while that menu is up it takes
  the pointer, so the strips stop moving (with the menu not posted the drag goes on).
- **A right click under a held middle button ON a waveform strip, and the next box in
  the empty strip** is read on the empty strip's own labels, not through the acting
  strip: the click's release closes the drag's gesture, so the window the drag leaves
  the empty strip on is noted at the click's moment. Times of the run; one `u` takes the
  box back. By a probe the receipt names; no row.
- **A wheel notch names its strip by its own pixel; a key does not.** The engine keeps
  one place for the pointer and is told one by every event, also by those that carry no
  pointer place: a FocusIn of any window of the program reaches it with
  pixel 0,0, which lies in the first strip (an Expose brought a pixel of the top row). A wheel notch (plain, Shift, Ctrl) took its
  strip from that place, so with the focus coming back and the pointer at rest it acted
  for the first strip. It takes the strip under its own pixel now, as the one-axis chords
  did (`wviewer::wheel`; rows `I2273-3b`). The arrow keys, `Z` and Ctrl-z in the viewer,
  and the keys the engine works out itself, still name their strip by the engine's
  pointer: after such an event, and until the pointer moves, a key acts for the first
  strip. Not cured here: the cause is in the engine's event entry (C), and pixel 0,0 is
  what a generated key with no place carries in the suites.
- **Under Shared X with a never-held strip first, the doors that are not a notch, a key,
  a box, a pan or a drag over the X numbers** (anything else that rebuilds the strips
  from the first strip's stored window) are not this issue's and were not driven.
- A right-click in such a strip (the strip menu) puts the strip on the acting strip's
  span and back within the click: one more redraw of the window, nothing else.

## Open

Cards 3 and 5 to 9 were built on the driver's rulings under a standing delegation, not on
a ruling of the user's; each card says how it is taken back.

1. **CONFIRM: the strip the gesture was made in is put on the span the others land on.**
   The card says the gesture "acts through" the first strip that holds a waveform; it
   does not say what the empty strip then shows. Built: it shows the same span (as every
   strip a box is drawn in shows the box). The other way: it stays on 0 to 10u. To take it
   back: the pointed strip is left out of the strips that are handed (its answer in
   `wviewer::x_gesture_begin`, the hand-over at the end of `wviewer::x_gesture_end`, its
   entry in `wviewer::x_bares`); the rows that read the empty strip's span turn.
2. **CONFIRM: the wheel's zoom keys (`Z`, Ctrl-z, View > `Zoom In` / `Zoom Out`) and the
   keys Left and Right follow**, with the wheel: they are the same two functions. The
   other way: the wheel alone. To take it back: `wviewer::pan_x` steps the pointed strip
   itself (its `stepper` is the pointed strip); the key rows of `I2273-3` turn.
3. **CONFIRM: a strip that never held a waveform is told by the model AND its window**:
   no waveform, neither mark of an emptied strip, and an X window that is a new strip's
   own (0 to 10u) or the one a gesture left it on (the note `xacted`). Built so that a
   typed X and a strip an older state brings are left alone. The other way: by the model
   alone (a typed X is then replaced by the gesture, and an older state's emptied strip
   is taken for a never-held one). To take it back: `wviewer::x_acting` is asked without
   the strips' windows (`wviewer::x_wins_if` answers nothing); rows `I2273-9` and
   `I2273-10` turn.
4. **CONFIRM: with Shared X ticked, a first strip that never held a waveform takes the
   stepping strip's window at a notch or a key made on ANOTHER strip.** The card names a
   gesture IN the strip with no waveform; here the pointer is elsewhere, but under Shared
   X the first strip's step is what every strip is handed, so the failure is the card's
   own (every waveform sent to microseconds). The other way: leave it (a Limit). To take
   it back: `wviewer::x_bares` names the pointed strip alone; rows `I2273-7` turn.
5. **CONFIRM: the strip stays a never-held one through every gesture door, not only
   through a gesture made in it.** Built: the note is written after a box, a pan, a drag
   over the X numbers, a notch, a key, a Fit and a replayed line, whichever strip the
   gesture was made in, so that a notch on a waveform strip followed by a box in the
   empty strip is read on the waveform strip (the failure this issue is about). The
   other way: only the window a gesture IN the strip gave it is noted, and a notch
   elsewhere makes the strip act by its own labels. To take it back:
   `wviewer::x_acted_keep` is called for the strip the gesture was made in alone; the
   rows of `I2273-8` that begin with a drag or a notch on the first strip turn.
6. **CONFIRM: the note is kept in a saved state**, as the other marks of the model are.
   The other way: taken out at the save, so that every strip with no waveform a state
   brings on a window other than 0 to 10u acts by its own labels. To take it back: the
   key `xacted` is taken off where the state's writer takes a key off; no row reads a
   state for it.
7. **CONFIRM: the way a gesture in the empty strip is given to the engine.** Built in the
   viewer, with no change of the engine: a middle-button drag is given to the engine as
   a drag in the acting strip (every Y of it moved into that strip), so that no rect
   carries another strip's figures while the button is down; for a box and a drag over
   the X numbers the empty strip's rect is the acting strip's twin inside the one call
   that commits the release. The other way: the engine itself reads the pointer through
   another graph's scale (a change of `waves_callback()` in `src/callback.c`). To take it
   back: `wviewer::x_pan_through` answers nothing and the engine is changed to read such
   a strip's pointer on the acting strip's rect; rows `I2273-8`, `I2273-12` and
   `I2273-13` are the ones that must hold after it.
8. **CONFIRM: the first strip of a sub-window that never held a waveform takes the
   stepping strip's window with Shared X off too.** Built so that a later tick of Shared
   X spreads a window on the run. The other way: only under Shared X (Open 4), and the
   tick then sends every waveform to the empty strip's own step. To take it back:
   `wviewer::x_bares` names the first strip only where Shared X is ticked; the last row
   of `I2273-11` turns.
9. **CONFIRM: a middle-button drag whose release never reached the window is let go at
   the next press of the middle button, and at a press of the right button whose state
   says the middle one is up, with no line of the session log.** Built so that the next
   drag and the next box are read as made (the engine kept the lost drag open: the next
   drag began where it stood, and a box was read from there). The other way: the lost
   drag is closed as a release closes it, with its line; or it is left open, as on the
   code before. To take it back: the two calls of
   `wviewer::mmb_lost` (in `wviewer::btn2_filter` and `wviewer::btn3_filter`) go; the
   rows of `I2273-13` about a drag and a box after such a press turn.

## How it is checked

`tests/headless/test_wave_bare_strip_gesture_2273.tcl`, registered for both arms. Band
`I2273-A` is pure and runs with no display; bands `I2273-1` to `I2273-14` (with
`I2273-3b`) and `I2273-S` need a display; band `I2273-L` needs the session log (`run_suites.sh --logdir`). Each
row that holds the cure was seen red on the code before it (the receipt says how); the
rows about an emptied strip, a lone strip in a second sub-window and a sheet hold what
is not changed and were green before. The helpers that send a notch or a key give their
Motion again until the engine's pointer names the strip (`i_point`): an event of the
window system's own, handled in the Motion's turn, had left the engine's pointer in the
first strip in 2 of 27 display runs of the suite (the receipt's logs), and a notch row of band `I2273-3` was red then.
