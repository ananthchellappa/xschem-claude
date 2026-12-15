# 2274 — Waveform Viewer: the right-button box and the middle-button pan ask the wheel's question, and a Log X strip that lost its place is marked

**STAMP:** `v1 claim=fixed tree=971122bfe stamped=2026-12-14 fix=taken open=7`

Item I of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
one card of the cards that waited for this batch
(`older-the-right-button-box-and-the-middle-button-pan-hand-a-time-window-to-a-strip-of-another-result-and-leave-a-log`,
option `build`: "The drawing engine's box and pan ask the same question as the wheel, and a
strip that lost its place is marked"), built with its recommendation under the user's words
of 10 December 2026 ("just go with your recommendation for all"). First written down as
Open 5 and Open 7 of issue 2187. Receipt:
`doc/claude/left_1915_batch/receipts/R14-I-fix.md`. Suite:
`tests/headless/test_wave_engine_box_pan_with_2274.tcl`.

## What a designer did and saw

1. **A time window on a strip of another result.** A transient on two strips (typed 1 to
   9 ns) and a noise spectrum of 1 kHz to 100 kHz, read beside it, on a third strip of its
   own. A zoom box dragged with the right button on a time strip: the noise strip was
   written the box's window too and lost its sweep (rows `J2274-1`, seen red). A drag with
   the middle button did the same. The other way round, a box or a pan on the noise strip
   moved the two time strips off their window.
2. **A strip typed apart.** Three strips of one transient, the third put on 1 to 2 ns in
   Graph > `Axes...` (Shared X off). A box or a pan on the first strip put the typed strip
   on the box (rows `J2274-2`).
3. **A pan below zero left the Log X strip behind.** Two linear strips and a Log X strip on
   the whole run. A middle-button drag of 60 pixels to the right as the first gesture: the
   linear strips began below zero, the Log X strip stayed on the whole run, and one
   Ctrl-wheel notch later the strips were far apart (rows `J2274-4`).
4. **The whole window left of the data.** Every strip on 0.3 to 0.5 ns, the run's lowest
   time 0.25 ns. Thirty keys Left and thirty Right: the linear strips came back, the Log X
   strip did not; `f` showed all (rows `J2274-6`; issue 2187's row `K2187-18` held it as a
   Limit).

**Why.** The box and the pan are the drawing engine's (`waves_callback()` in
`src/callback.c`). It handed the pointed strip's window to every strip its X-link rule
names (`graph_shares_x()`), and the viewer's strips carry no `sim_type` token, so that is
every strip of the sub-window. A Log X strip handed a window that begins at zero or below
kept its window (`graph_x_hand()`), and nothing remembered that it had been with the
others.

## What it does now

**In the Waveforms window the right-button box and the middle-button pan hand the pointed
strip's window to the strips that showed its span before the gesture, as the wheel does**
(`wviewer::x_withs`, the wheel's own question, issue 2187). Every other strip that holds a
waveform is left on its window.

- **A strip of another result on its own sweep is not handed the window** (the noise
  strip beside the time strips, and the time strips at a box on the noise strip; rows
  `J2274-1`). One `u` after a box puts back the strips that moved; `U` gives it again.
- **A strip typed apart stays on what was typed**; a box or a pan ON it moves it alone
  (rows `J2274-2`).
- **Strips on one span move together as before**, a Log X strip in its powers (issue
  2141; rows `J2274-3`).
- **Where the window begins at zero or below, a Log X strip begins at its result's lowest
  point and ends where the window ends**, as at a wheel notch (`wviewer::x_handed`; rows
  `J2274-4`; issue 2141's rows `R2141-5` and `R2141-10` are turned: the strip kept its
  window there). So a pan below zero and back leaves the strips on one right edge, and
  a notch after it keeps them there.
- **A Log X strip that has no place at all is marked.** When the whole window goes left
  of the strip's lowest point, the strip stays on the window it shows, its strip in the
  model takes the key `xlost` with that window, and one sentence is said in the Command
  window:
  `wviewer: strip 2 is on Log X and has no place for a window left of its first point: it stays on the window it shows and goes with the other strips again when their window is back on the data; f shows all.`
  While the strip stands on that window and the pointed strip's window is still left of
  the data, the strip counts as with the pointed strip (`wviewer::x_lost_with`), so the
  drag, the key or the notch that brings the window back onto the data hands it over and
  the strip is with the others again (rows `J2274-5`, `J2274-6`). The mark then goes. The
  same for the keys Left and Right and the wheel (`wviewer::pan_x`,
  `wviewer::wheel_zoom`).
- **A Log X strip the designer typed apart is never marked and never handed the pan**
  (rows `J2274-5`, the second part): it was not with the pointed strip before the
  gesture.
- **A strip that holds no waveform is handed the window as before** (one Graph > `Add
  Graph` made, one a delete emptied, whatever window it shows; rows `J2274-7`), and a
  gesture made IN a strip a delete emptied is handed to every strip as before. What an
  emptied strip shows is not this issue's.
- **Two results of one kind on one window move together as before**: a strip of the
  pointed strip's scale that shows its window goes with it, whatever result its curves
  are of (rows `J2274-7`, two transients).
- **With Graph > `Shared X Axis` ticked every strip of the sub-window takes the box and
  the pan as before**, a strip of another result too (rows `J2274-8`: a noise strip
  beside two time strips, all three on the first strip's window by Shared X). Shared X
  is one window for every strip, and the wheel asks no question there either (issue
  2187). The strips that take it are the ones the rebuild under Shared X gives the
  first strip's window (`wviewer::x_shared_in`, the condition of
  `wviewer::shared_graphs`); where the first strip's X kind is the user's and a strip's
  is not (issue 2082), that strip is asked the wheel's question as with Shared X off.
- **A pan is no undo step, as before**; the mark is written with no step of the history.
- **The session log**: the line of a box (`wviewer::zoom_to`) and of a pan
  (`wviewer::zoom_to ... pan`) names the strips that moved, so the strip of another result
  is not in it any more; given again on a viewer built the same way the lines end on the
  session's windows, a pan past the data and back included (rows `J2274-L`, on the arm
  with the session log on).
- **The line of a pan or a box carried out again** (`wviewer::zoom_to`, what a replay of
  the session log does) **sets the mark as the gesture's end does**
  (`wviewer::x_line_marks`): the lines of four drags that took the window left of the
  data, given to a viewer built the same way, leave the Log X strip marked with the
  sentence said once, and the first drag back by hand brings it back with the others
  (rows `J2274-9`, red before: the strip stayed behind).
- **While a strip is left behind the status line of the Waveforms window says so**, in a
  short form: `Log X strip 2 left behind: f shows all` (the strips' numbers as the
  sentence counts them; `wviewer::x_lost_status`, through `wviewer::status_note`). The
  word goes with the mark (rows `J2274-10`).
- **The mark goes when what it says is over** (`wviewer::x_marks_tidy`, asked at the end
  of every box, pan, notch, key, Fit and replayed line): after a box on the Log X strip
  itself, after `f`, and under Shared X when the strips are together again (rows
  `J2274-10`, the first two red before; under Shared X the row that needs it is the one
  where `u` and `U` bring the mark back before the drag back, red with
  `wviewer::x_marks_tidy` doing nothing). A gesture that was open when the window is
  closed with a button down goes with the window (row `J2274-10`, red before).
- **A linear window's lower end that a pan out and back left a hair off zero is zero**
  for the question between a linear and a Log X strip (`wviewer::x_dust_off`: within a
  millionth of the window's width): after a pan of 700 pixels below zero and back the
  Log X strip is on the window it began on and takes the next box with the others (rows
  `J2274-11`, red before: it was sent eight decades down).
- **A box beside a Log X strip of the same result that is NOT on the span** (typed to 1
  to 2 ns beside two linear strips on the run) leaves that strip on its window (rows
  `J2274-11`, red on the code before this issue, which handed it the box in powers).
- **Graphs embedded in a schematic's sheet are as before** (rows `J2274-S`): the engine
  asks the viewer only in a Waveforms window.

Code: `waves_hand_x()` in `src/callback.c` (asked by the two arms of `waves_callback()`:
the middle-button pan in a plot and the right-button box); `wviewer::engine_hand` (the
answer), `wviewer::x_gesture_begin`, `wviewer::x_gesture_end`, `wviewer::x_gesture_marks`
(the gesture, opened and closed by `wviewer::btn2_filter` and `wviewer::btn3_filter`),
`wviewer::x_shared_in` (Shared X), `wviewer::x_lost_with`, `wviewer::x_lost_step`,
`wviewer::x_lost_say` (the mark), `wviewer::x_marks_tidy`, `wviewer::x_lost_status`,
`wviewer::x_line_marks`, `wviewer::x_dust_off`,
`wviewer::x_withs`, `wviewer::wheel_zoom`, `wviewer::pan_x` in `src/wave_viewer.tcl`.

Issue 2187's Open 5 and Open 7 are answered here; issue 2141's Open 1 is answered for the
box and the pan (the strip begins at its lowest point).

## Limits

- **`f` goes on showing all**, and it is the way back for a strip left on another span by
  any door this issue does not reach.
- **A box no longer puts strips together that were apart.** Strips of one result that
  parted (issue 2187's Limits: forty notches out on the Log X strip) stay apart at a box
  or a pan; `f` puts them together.
- **The mark is a key of the strip's model nobody sees** (as `yemptied` and `ytyped`
  are): nothing is drawn on the strip. The sentence is the Command window's; with the
  Command window closed it is where the viewer's other sentences are then. The status
  line of the Waveforms window carries the short form.
- **The status line has one place for a word**: an edit's undo point, and `u` or `U`,
  take the short form off; it is said again at the next box, pan, notch or key while the
  strip is still left behind.
- **A mark that still holds is kept in a saved state** (by the code; the state's writer
  is not changed) and says nothing there unless the strip comes back on exactly that
  window with the pointed strip left of the data. A window typed for a marked strip in
  Graph > `Axes...` leaves the mark until the next box, pan, notch, key or Fit takes it
  off; a state saved in between carries it.
- **The line of a pan sets the mark from the windows the line names**: the strips that
  were with the moved strip before the line. A line edited by hand to name other strips
  is carried out as written.
- **A linear strip left behind by powers no number holds** (forty notches out on the Log
  X strip) is not marked: the card names the Log X strip.
- **A marked strip goes with whichever linear strip of its sub-window is pointed at while
  that strip's window is left of the data**, also one the designer typed there on
  purpose; a strip typed apart on the data never takes it.
- **The left-button drag over the X numbers (under the X axis) and `f`** do not ask the
  question: the drag hands its window to every strip that shares the X, as before, and a
  Log X strip with no place keeps its window there. In a strip that never held a
  waveform the drag is read on the strip it acts through (issue 2273, row `I2273-11`).
  After `f` no strip is marked.
- **A gesture that reaches the engine by no button filter** (a typed `xschem callback`)
  is made as before this issue.
- With the pointer in a strip that holds no waveform and acts through itself (a strip a
  delete emptied), every strip is handed the window as before, a strip of another result
  too.

## Open

1. **CONFIRM: a strip that holds a waveform and is not on the pointed strip's span is
   left on its window by a box and a pan.** The card says the box and the pan ask the
   wheel's question; at a wheel notch such a strip steps by itself. Built: it stays (a
   box has no step for a strip on another span). The other way: it zooms or pans by
   itself over the same pixels.
2. **CONFIRM: "marked" is a key of the strip's model and one sentence.** The card did not
   size the mark. Built: the smallest mark the viewer has (a key nobody sees, as the mark
   of an emptied strip) and one sentence in the Command window when it is set. The other
   way: a sign drawn on the strip while it is behind.
3. **CONFIRM: a window that begins at zero or below starts the Log X strip at its lowest
   point, at a box and a pan as at a wheel notch.** Issue 2141's Open 1 held the other
   state (the strip keeps its window); the card's own example (a pan below zero as the
   first gesture) needs this one.
4. **CONFIRM: a strip that holds no waveform, two results of one kind on one window, and
   every strip under Shared X, are handed a box and a pan as before.** The wheel's
   question names none of them; leaving them out would have changed what an emptied
   strip shows after a box elsewhere (the user's kept question), parted two transients
   a designer compares, and left a strip apart with Shared X ticked.
5. **CONFIRM: the line of a pan or a box carried out again sets the mark** (built in the
   one proc the line calls, `wviewer::zoom_to`): a Log X strip the line does not name,
   that was with a linear strip the line moves left of its data, is marked. The other
   way: a replayed line sets no mark, and a drag back by hand after a replay leaves the
   strip behind. To take it back: the call of `wviewer::x_line_marks` is taken out of
   `wviewer::zoom_to`; rows `J2274-9` turn.
6. **CONFIRM: the status line's short form is `Log X strip <numbers> left behind: f
   shows all`**, set with the mark and taken off with it. The other way: the sentence
   alone. To take it back: `wviewer::x_lost_status` writes nothing; the status line's
   rows of `J2274-10` turn.
7. **CONFIRM: a lower end within a millionth of the window's width from zero is zero for
   the question between two scales.** The other way: the strips that came back together
   after a pan below zero stay apart by that hair, and the next box sends the Log X strip
   decades down. To take it back: `wviewer::x_dust_off` answers the window as it came;
   the dust row of `J2274-A` and the pan row of `J2274-11` turn.

Cards 5 to 7 were built on the driver's rulings under a standing delegation, not on a
ruling of the user's.

## How it is checked

`tests/headless/test_wave_engine_box_pan_with_2274.tcl`, registered for both arms. Band
`J2274-A` is pure and runs with no display; bands `J2274-1` to `J2274-11` and `J2274-S`
need a display; band `J2274-L` needs the session log (`run_suites.sh --logdir`). The
turned rows: `K2187-18` of `test_wave_wheel_two_scales_2187`, `R2141-5` and `R2141-10` of
`test_wave_zoom_other_scale_2141`.
