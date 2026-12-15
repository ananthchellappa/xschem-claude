# 2221 — Waveform Viewer: a delete leaves the X and Y windows of the strips that stay as they were

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-11 fix=taken open=2`

Item NA of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
one card of the round's decision page, taken by the user on 10 December 2026 with its
recommendation (`older-graph-delete-and-the-delete-key-fix-the-x-and-y-windows-of-every-strip-they-leave`,
option `build`; first written down as finding F1 of item N1, issue 2161). Receipt:
`doc/claude/left_1915_batch/receipts/R12-NA-fix.md`. Suite:
`tests/headless/test_wave_delete_keeps_windows_2221.tcl`.

## What a designer did and saw

A run is plotted in the Waveforms window, one strip per output, nothing zoomed. One strip is
deleted (Graph > `Delete...`, or a waveform is clicked and the Delete key pressed). The
bench is run again, longer or with a higher swing, and the new result is read with Ctrl-R.

Every strip that stayed showed the new curves cut off where the old run had ended: measured
on a run of 10 ns and 1 V followed by one of 20 ns and 2 V, the strips stood on 0 to 10 ns
and 0 to 1. Nothing said so; a curve cut off like that reads as a run that ended early.

The cause: before it removed anything, the delete (`wviewer::delete_items`) wrote the X and
Y window every strip showed into that strip, the strips nobody had zoomed included. From
then on they were no longer automatic. It was so for a whole strip deleted and for one
waveform deleted (both measured).

## What it does now

A delete leaves the windows of the strips that stay as they were:

- A strip nobody zoomed stays automatic: the next run, read with Ctrl-R, is shown whole in
  it.
- A strip somebody zoomed (a box, a drag of an axis, a pan) stays on that zoom.
- A strip that lost one of its waveforms keeps an axis somebody moved; an axis nobody moved
  is fitted to the waveforms that are left, as it is when a waveform is added (the viewer's
  one rule for a strip whose waveforms changed, `wviewer::view_entries`). Before, such a
  strip kept the Y window it showed with the deleted waveform, held from then on.
  Measured both ways: a strip zoomed by a box, or in Y alone, that loses a waveform keeps
  both numbers exactly; a strip whose X was set by hand on every strip of the sub-window
  and that loses one of two waveforms is fitted again in Y over that X window (0 to 1
  became 0.5 to 0.8 beside neighbours still on 0 to 1; before, it stayed on its Y).
- A strip the delete EMPTIES (its last waveform deleted) stays, and it goes on showing the
  X and Y window it showed, as before this issue. So what a designer does next lands where
  it did: a right-button box drawn in the emptied strip puts every strip on the place of
  the box inside the data's range; under Shared X, with the emptied strip the first of its
  sub-window, a marker, a waveform moved between two other strips or a strip moved leave
  every strip on the data's range. A longer run read with Ctrl-R leaves the emptied strip
  on its window, and the strips that hold a waveform show the run whole (with Shared X
  off; with Shared X on the emptied strip reads the longer run with them since issue
  2279's repair pass, 2026-12-13). A waveform
  plotted into the emptied strip later kept the Y window of the waveform that left when
  the strip had no unit, as before (issue 1945, Limits and Open 5: the user's question,
  not answered by this issue; answered since, and built as issue 2279 on 2026-12-13: the
  plot that fills the strip fits it).
  How: its X is carried on screen from one rebuild to the next and not stored until a
  door that carries nothing is taken (Limits, "The doors that carry nothing"; stored
  in the first strip of a sub-window, Shared X would hand it to every strip and hold them
  all on it, which is this issue's fault); its Y is held in that one strip, as it was
  (`wviewer::emptied_carry_x`, `wviewer::emptied_hold_y`). Under Shared X the tick itself
  and `u` or `U` hand the first strip's X to the others and take away the X a strip
  carried when the first strip names none; a strip with no waveform keeps its own there
  (`wviewer::empty_keeps_x`), so `u` after a box drawn in the emptied strip shows it on
  the window it showed, and a second box lands inside the data's range.
- Graph > `Delete Empty Strips` (the key `e`), the next key after a delete that left empty
  strips, leaves the windows of the strips that stay as the delete does; and so does a
  marker placed (the key `m`): the markers are kept, no window is stored. `u` after
  either shows every strip as it stood.
- `u` gives back what the delete took, each strip as it stood: a zoomed strip that was
  deleted comes back on its zoom, and every other strip is automatic. `U` takes it away
  again.

It is one undo step and one line of the session log, as before, and the line is the one it
was (`wviewer::delete_items` with the strips, the waveforms and the markers by number).

The delete now carries the view the way Graph > `Close SubWin` and Graph > `Keep Selected
Only` do (`wviewer::view_take`, `wviewer::view_keep`; the step holds its own view,
`wviewer::step_holds_view`).

## Limits

- A strip that was already held on a window before this change (by an earlier delete in a
  session that is still open, or in a saved state written then) stays held: nothing looks
  for windows the old code stored. Graph > `Axes...` or a full view (`f`) brings a longer
  run into view there, as before.
- A move and a split still hold every strip on the window it shows: a strip moved, a
  waveform moved to another strip or to a new one, Graph > `Split Strip` (each measured:
  Open 1). Issue 1945's Limits name a move and a split on purpose, and its questions are
  open with the user. A marker moved or deleted through the engine goes the marker's new
  way by the code (the same hook); not measured.
- An empty strip made by Graph > `Add Graph` shows the window of an empty strip (X 0 to
  10u, Y 0 to 2) beside the others, as before this issue; only a strip a delete emptied
  goes on showing what it showed. (One case moved: under Shared X, a strip added AFTER a
  delete used to take the first strip's window, because the delete had stored it there;
  it now comes up as a strip added with no delete before it does. Measured by the second
  reader's probe, not held by a row.)
- **The doors that carry nothing.** The emptied strip's X is carried on screen, not
  stored, and four doors rebuild the window from what is stored alone: another result, or
  the same one, shown from the results bar (`wviewer::rawbar_load`,
  `wviewer::display_raw`); Session > `Save State` and `Load State`; the window closed and
  its state restored (`wviewer::snapshot`, `wviewer::restore`). At each of them the X the
  emptied strip shows is written where the code before this issue had it: into the strip
  for the two doors of the results bar, into the saved state alone for a saved state
  (saving changes nothing in the window on screen); `wviewer::emptied_x_held`. So the
  strip comes back showing what it showed, and a box drawn in it lands in the data's
  range. The price, in true words: **after one of these doors the emptied strip's X is
  held again.** With it the first strip of its sub-window under Shared X, the strips of
  that sub-window are held on it, and a later, longer run is cut there, as before this
  issue; `f` or Graph > `Axes...` brings it into view. Under Shared X with the emptied
  strip NOT the first, its X is written into the first strip too when that one names
  none (the others are drawn on the first strip's X, so nothing else would show it): the
  sub-window is held on it from that door on, as before this issue. A strip Graph > `Add
  Graph` made that never held a waveform is not stored at these doors, and a strip whose
  X was typed keeps what was typed. Since the last pass a strip with ONE typed Y end is
  taken as any other emptied strip, a tab that is not in view when the state is saved is
  written with the X its emptied strip showed when the tab was left, and a file the
  results bar refuses writes nothing.
- **(Cured by issue 2271: the doors now write the X the strip had when the delete emptied
  it, kept beside the strip, and the zoom is dropped. What follows is how it stood until
  then.) With an emptied strip in the sub-window, a zoom made AFTER the delete survives
  these doors and is held.** What is written at the door is the X on screen at the door, not
  the X the delete left: the viewer keeps no copy of that one (the carried view records
  the emptied strip's X as blank on purpose, so that it is carried again at the next
  rebuild). So: a waveform deleted, a right-button box drawn, then the results bar or a
  state saved and loaded. Under Shared X every strip of that sub-window stays on the box
  and is held there, the next, longer run included (the first strip and the emptied
  strip hold it; it goes into the state file). With Shared X off the emptied strip alone
  holds it. Before this issue the strips came back on the window they showed at the
  delete, and with no emptied strip in the sub-window the zoom is dropped at these doors
  on every code. `f` frees the strips that hold a waveform and not the emptied one,
  which stays on the box, held (with Shared X off; under Shared X `f` frees the emptied
  strip with the others since issue 2279's repair pass). Nothing is off the data. Not built in the last pass: it needs the delete's X kept in the
  carried view (`wviewer::emptied_carry_x`, `wviewer::drawn_records`).
- **A door taken after a longer run puts the strips back on the earlier run's range.**
  Shared X on, a strip emptied, a longer run read (the strips that hold a waveform show
  it whole; the emptied one showed what it showed and, since issue 2279's repair pass,
  shows the longer run with them), then one of these doors: every strip
  of the sub-window is put on the emptied strip's X and held there, as they all were
  before this issue. A state saved and loaded at once does not give back the picture
  that was saved. `f` brings the run back into view.
- **`Save State` while a command of the schematic window is under way** (the viewer's
  context cannot be entered) saves the emptied strip with no X, and nothing says so: it
  comes back on the window of an empty strip after `Load State`. Before this issue the X
  was in the model and was saved.
- **Log and linear strips mixed under Shared X.** Log X on one strip, Shared X on, that
  strip emptied: after one of these doors the first strip takes the emptied strip's X
  turned into its own scale (`wviewer::x_unit`), 0.25 ns to 10 ns on the suite's run, so
  the linear strips lose their first quarter of a nanosecond, held. Before this issue it
  was broken another way (the emptied strip read "0..-8" and a box sent the linear
  strips to 0.00022 to 0.010).
- **A strip with one typed Y end shows another Y after the delete than before this
  issue** (Y min typed -1, Y max automatic: -1 to 2 now, -1 to 1 before), before any
  door: the delete holds the Y of a strip only when the model names neither end
  (`wviewer::emptied_hold_y`). The last pass's change is about X and does not touch it.
- **A window set by hand does not survive these doors, and a marker no longer hides
  that.** In a sub-window that holds NO emptied strip (with one: the bullet above), a
  strip zoomed by a box, a drag or a pan and never stored (no move, no split, no
  Graph > `Axes...`) comes back automatic after the results bar or after `Save State` and
  `Load State`. Before this issue a marker placed, the key `e` or a delete stored every
  window on screen by a side effect, and a zoom made before one of the three survived;
  with none of the three it never did. Open 2.
- **A waveform plotted into the emptied strip kept that strip's Y window when it had no
  unit** (the Y is held in that one strip, as before this issue), so a later, higher run
  was cut in Y in that one strip; `f` fitted it. Issue 1945, Limits and Open 5: the
  user's question, not answered here. (Answered by the user on 2026-12-12 and built as
  issue 2279, 2026-12-13: the plot that fills the strip now fits it. While the strip is
  empty it still shows the Y the delete held.)
- **(Cured by issue 2273: the box acts through the first strip that holds a waveform. How
  it stood:) A right-button box drawn in a strip that never held a waveform** (one Graph > `Add
  Graph` made) is read through the window of an empty strip (X 0 to 10u) and sent to every
  strip of the window: they land far outside the data. Older than this issue. One half is
  new: under Shared X, once something was deleted, a box drawn in such a strip does this
  too; before this issue the delete had stored the first strip's X, the fresh strip was
  drawn on it, and the box landed in the data's range by that accident. `u` takes the box
  back; `f` fits. Open 3.
- **Under Shared X the emptied strip keeps the earlier run's X beside the others** after a
  longer run is read: the strips that hold a waveform show the run whole and the emptied
  one shows what it showed. A box drawn in it is read by its own labels. (TURNED by
  issue 2279's repair pass, 2026-12-13: under Shared X a strip a delete emptied reads
  the X the other strips of its sub-window read, the longer run here.)

## Open

1. A move and a split still write the window every strip shows into the strips, by the
   cause this issue cured for the delete (the full fold,
   `wviewer::capture_live_graph_state`). Measured on the code before this issue and after
   it alike, each on four untouched strips followed by a run twice as long and twice as
   high read with Ctrl-R:

   | the command | how a designer reaches it | at the next run |
   |---|---|---|
   | `wviewer::move_strip` | a strip dragged to another place | every strip on 0 to 1e-08 and 0 to 1, cut off |
   | `wviewer::move_trace`, `wviewer::move_traces` | a waveform dragged onto another strip | the same |
   | `wviewer::move_trace_to_new_strip` | a waveform given a strip of its own | the same (the new strip stores X alone) |
   | `wviewer::split_strip` | Graph > `Split Strip` | the same (the new strip stores X alone) |

   Options: leave; or give them the delete's way. Not built: issue 1945's Limits name a
   move and a split on purpose ("these commands write the view into the strips"), and the
   questions of that issue are open with the user (`rule 1945`): the user's by name.
   ONE PART OF IT IS BUILT since issue 2279's repair pass (the user's answer of
   2026-12-13 on the page of decisions): the strip a move leaves with no waveform is
   marked like one a delete emptied, so the plot that fills it fits its Y and gives the
   stored window up. The move still stores the window of every strip, the strips that
   keep a waveform included: the table above reads as it did.

2. A window set by hand and a saved state (the closing read, F9). `Save State` writes what
   is stored, and a zoom made with the mouse is not stored; before this issue a marker
   placed, the key `e` or a delete stored it by a side effect. Options: leave (the driver's
   recommendation: a saved state does not hold a view zoomed by hand, with or without a
   marker); or `Save State` holds the windows on screen always. Not built: two sensible
   behaviours.
3. BUILT BY ISSUE 2273 (was: open): a box, a wheel step or a pan in a strip that holds no waveform (the closing read, F4).
   Options: leave; or it acts through the first strip of its sub-window that holds one
   (the driver's recommendation, for the third batch). Built for the strip that NEVER held a
   waveform; a strip a delete emptied is as it was.

## How it is checked

`tests/headless/test_wave_delete_keeps_windows_2221.tcl`, registered for both arms: a whole
strip deleted and the Delete key on a selected waveform, each followed by the longer and
higher run read with Ctrl-R; a strip that loses its tallest waveform (it is fitted to the
one that is left); the strip a delete empties (what it shows, a box drawn in it, the
rebuilds after it, a waveform plotted into it, `u`, the longer run; under Shared X a box
drawn in it, `u` and a second box, and Graph > `Axes...` on another strip); the doors that carry nothing (band NA2221-X:
another result and the same one from the results bar, `wviewer::display_raw`, a state
saved and loaded, the window closed and restored; at each the emptied strip shows what it
showed and a box drawn in it lands in the data's range, with Shared X off, on, and on with
the last strip emptied and the longer run read; Shared X on with the first strip emptied
and a strip moved after the door; the controls: a first strip that never held a waveform
is not stored, saving a state leaves the window's strips to the letter with Shared X off
and on, a typed X stays; and the last pass's rows: a strip with one typed Y end, a tab
not in view when the state is saved, a file the results bar refuses);
Shared X on
and the emptied strip first, then a move of a waveform, of a strip, a marker; `Delete Empty
Strips`; a marker placed; a zoomed strip that stays and one that goes and comes back
with `u`; the walk of `u` and `U` with an edit before the delete; with the session log on,
the delete's line and its replay. The fence `tests/headless/test_wave_grid.tcl` held the
delete to the old way on purpose (its list `gx_pre`, row GX3); the delete, and `Delete
Empty Strips` with it, moved to the list of the commands that carry the strips forward
(`gx_must`, rows GX1 and GZP20), and its row GV18 held the marker's hook to "the model
takes the windows on screen": it takes none now.
