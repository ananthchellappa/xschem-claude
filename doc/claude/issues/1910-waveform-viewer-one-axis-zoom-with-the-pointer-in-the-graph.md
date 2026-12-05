# 1910 — Waveform Viewer: one-axis zoom with the pointer in the graph (Ctrl-Shift-wheel X, Alt-Shift-wheel Y)

**STAMP:** `v1 claim=fixed tree=7f86348f4 stamped=2026-12-04 fix=taken open=7`
The user, 2026-12-04: "In Waveform Viewer, to zoom (only) horizontally, we have to move
mouse pointer to x-axis and Ctrl-scroll (wheel). Please implement support for same with
Mouse pointer IN the graph area and Ctrl-Shift-scroll_wheel. And, in Waveform Viewer, like
above request, do similar for vertical zoom - where, currently, user has to move pointer
to y-axis area and Ctrl-scroll - ensure that vertical (only) zoom is available with
pointer IN the graph area and Alt-Shift-Scroll_wheel".

## What the two chords did before

Neither had a bind on the viewer's canvas, and Tk gives such a chord to a bind that names
fewer modifiers. Measured on the build before the change with the wheel sent to the plot
area of a strip (rows WA4 and WA7 of the suite, red there): Ctrl-Shift-wheel ran the
Ctrl-wheel zoom of both axes, and Alt-Shift-wheel ran the Shift-wheel pan of X.

## What is built

The chords are Tcl, in `src/wave_viewer.tcl`. The engine changed in one place, the rule
that reserves the row under the X numbers (`graph_sweep0_fits`, src/draw.c; see "The plot
box holds still" below).

- `wviewer::strip_bindings` binds `<Control-Shift-Button-4>`, `<Control-Shift-Button-5>`,
  `<Alt-Shift-Button-4>`, `<Alt-Shift-Button-5>`, and the same two modifier sets on
  `<MouseWheel>`. Each calls `wviewer::wheel_bind` with the new `mods` word `ctrlshift` or
  `altshift` and ends in `break`.
- `wviewer::wheel` takes the two words. `ctrlshift` calls `wviewer::wheel_zoom` with its
  `axis` argument `x`, `altshift` with `y`: the two arms issue 0191 built for Ctrl-wheel
  over the numbers of an axis. The window of each strip comes from the engine
  (`xschem get graph_axis_wheel_map` through `wviewer::axis_wheel_window`), anchored at
  the pointer's pixel. X is written on every strip of the pointed subwindow, Y on the
  strip under the pointer alone.
- The strip is the one under the event's own pixel (`wviewer::strip_at_pixel`). When that
  pixel is in no strip, it is the strip the pointer mirror names
  (`wviewer::graph_at_pointer`), as for Ctrl-wheel. A wheel that arrives with no pointer
  motion before it leaves the mirror on the strip the pointer was over last; Ctrl-wheel
  over the numbers of an axis is protected from that by the engine's margin test, and a
  Y zoom in the plot area has no such test.
- Ctrl-Alt-Shift-wheel is bound to nothing, in both spellings. It names both axes, and
  without a bind of its own Tk gives it to whichever of the two chords was bound last.
- Wheel, Shift-wheel and Ctrl-wheel are not touched: their binds and the three arms of
  `wviewer::wheel` are the lines they were.

The engine was asked first whether it answers for a pixel inside the plot area. It does:
`graph_axis_wheel_map` (src/draw.c) clamps the pixel to the plot box and anchors at it,
so a pixel inside the box is taken as it is (rows WA4 and WA7 compare the strip's window
after the event with the engine's answer for that pixel, and with the window Ctrl-wheel
gives over the numbers of the axis at the same pixel along it).

## The plot box holds still (the close of this issue)

Found while the chords were built, and measured by the verifier on a dc sweep and an ac
sweep: a zoom step could change the HEIGHT of the plot box. On a dc sweep (`vsweep`) about
three Alt-Shift steps in ten did, the value under the pointer moved by up to 22 px, and
six steps in and six out did not come back. On an ac sweep (`frequency`) 64 of 240
Ctrl-Shift steps did, and the Y under the pointer moved 13 px on an X-only zoom. Ctrl-wheel
had the same step before this issue (row CV2c of `tests/headless/test_wave_axis_zoom.tcl`
was red on the build before the change with 0.627 before and 0.747 after).

The cause: the engine reserves a second row under the X numbers on demand
(`setup_graph_data`), and `graph_sweep0_fits` decided the demand of the first slot's sweep
name by asking where the first X number and the bottom Y number stood. Both move with the
window, so the row came and went with it.

The cure, in `graph_sweep0_fits`: the row is a matter of the name and the text size alone,
never of the X or Y window. A name that could meet an X number of ordinary width
(`GRAPH_SWEEP0_XNUM` em) standing on the box's left edge has the row for good (`vsweep`,
`frequency`); a short one (`time`) never has it. A number that still meets a name on the
X-number row (a wide Y number on the box's bottom edge, an X number wider than the one
assumed) is not drawn: the name is kept and the number yields in `draw_graph_grid`, the
rule a squeezed strip already had. A cure in the viewer (slide the window after the zoom so
the value is back under the pointer) was tried first and taken out: the slid window put the
lowest number back on the edge and the row came back.

## A drag let go with Shift or Alt down ends (the close of this issue)

The viewer swallows Shift+B1 and Alt+B1 on its canvas (issue 0149: the schematic's rubber
band, copy drag and unselect have no meaning on a graph), the release included. So a
button-1 drag begun by a plain press and let go while one of the two keys was down was
never ended: a cursor stayed grabbed and jumped to the next click 250 px away, a strip
reorder was lost and stayed armed. It is older than this issue, but both chords hold Shift
and one holds Alt, so a user who turns the wheel during a drag and lets the button go
before the keys walks into it.

`wviewer::strip_release_modified`, bound to `<Shift-ButtonRelease-1>` and
`<Alt-ButtonRelease-1>` in `wviewer::strip_bindings` (Tk gives those two binds every
release that carries Shift or Alt beside other modifiers: Ctrl-Shift, Alt-Shift, Ctrl-Alt,
all three). When a press of that canvas waits for its release (`b1_down`, set by
`wviewer::strip_drag_press`, cleared by `wviewer::strip_drag_release`) the release is
handled as the plain bind handles it, with Shift and Mod1 taken out of the state handed to
the engine: `waves_selected` (src/callback.c) gives no event that carries Mod1 to a graph,
so with the bit left in the cursor stays grabbed (seen with the line taken out). When no
press waits, the release is swallowed as before: sent on alone, the engine reads it against
the click anchor of an older press, and with the test taken out a Ctrl-Shift click on the
pixel of the last plain click toggled the trace bold. Ctrl alone had no hole (no bind of
its own, the plain release takes it); the middle-button pan had none either (row WR3).
The press and the motion with Shift or Alt are swallowed as they were, so a drag stands
still while one of the keys is held and goes on when it is let go.

## Rows

`tests/headless/test_wave_wheel_axis_1910.tcl`, registered in both lists of
`tests/run_regression.tcl`.

- WK0 to WK4, display arm, two analog waves on a transient, a dc and an ac sweep: the plot
  box and its row (`xschem get graph_text_metrics`) after every step of each chord, at
  five pointer places, four steps in and four out, on both strips of the dc and the ac
  sweep; the value under the pointer on the zoomed axis and on the other one; the way
  back; which sweeps have the row at 10 and at 18 pt; a wide Y number on the bottom edge
  of a transient strip is not drawn, the name is, the other numbers are
  (`xschem get graph_drawn`). Red on the build before the engine change: WK1, WK4 (two
  rows) and the WK2 rows of Alt-Shift on the dc sweep and of Ctrl-Shift on the ac sweep.
- WL0 to WL2, display arm: each chord with Lock and NumLock in the state, both spellings
  and directions; no tag after the canvas's own hears one of the nine binds' events (red
  with the `break` of any one bind taken out).
- WR1 to WR5, display arm: a cursor drag, a strip reorder and a middle-button pan let go
  with each modifier set down, read after the next plain click-drag elsewhere; a click
  whose press carried Shift or Alt never reaches the release seam; the record of a
  waiting press goes with the window (`wviewer::forget`).

- WAP1 to WAP5, both arms: which callee each `mods` word of `wviewer::wheel` reaches, with
  which strip and axis, the callees replaced by recorders; the three older words as
  controls; an unknown window.
- WAP6 to WAP9, both arms: the nine sequences in the text of `wviewer::strip_bindings`,
  and the three older ones as controls.
- WAP10, both arms: the strip generator writes no digital token (see the limits).
- WA1 to WA21, display arm, wheel events on the real viewer's canvas, the windows read off
  the strips after each event: a viewer with no results (each chord zooms the empty
  strip's window on its one axis, to what Ctrl-wheel gives there); strips nobody zoomed yet; each
  chord against Ctrl-wheel over the numbers of its axis and against the engine's answer,
  both ways, in both spellings of the wheel; the value under the pointer before and after;
  one step in and one out; the chord in the margins; the pointer mirror left on another
  strip; Ctrl-Alt-Shift-wheel; the three older gestures in both spellings; logarithmic X
  and Y; X shared and not shared, with strips on different windows; two subwindows; the
  binds on the live canvas; no background error.

Row G1s of `tests/headless/test_wave_viewer.tcl` lists every sequence the viewer's canvas
may carry; the nine new ones are added to it.

The tolerance of the "same value under the pointer" rows is one thousandth of a pixel in
data units. A window crosses from the engine to the strip as decimal text, so byte
equality is not owed; a wrong anchor is off by a share of the window.

## Limits

- No strip of the viewer is a digital one: `wviewer::graph_props` writes no such token
  (row WAP10). On a digital strip the engine answers the Y window in the other pair of
  tokens, and the Y arm of `wviewer::wheel_zoom` writes `y1` and `y2`.
- The chords act on the Waveform Viewer only. A graph embedded in a schematic and the
  schematic canvas are as they were (open item 2).

## Open

1. **The rule for the row under the X numbers is a visible choice the user has not
   ruled on.** A dc or an ac strip now always spends that row (before, only while its
   name met a number), and on a transient strip a wide Y number on the box's bottom edge
   is not drawn where the row used to open for it. The other way to keep the box still
   would be to reserve the row on every strip.
2. **A graph embedded in a schematic, and the schematic canvas, do not have the two
   chords.** Measured with the wheel sent to the engine (`xschem callback`) on a private
   display, with the default wheel table and with the wheel rows of
   `src/cadence_style_rc`. Over the plot area of an embedded graph Ctrl-Shift-wheel is
   the Shift-wheel zoom: X alone, anchored at the pointer, 0.8 of the window in and 1.2
   out, so one in and one out do not give the window back. Alt-Shift-wheel leaves the
   graph and the canvas as they are: Alt takes the event away from the graph
   (`waves_selected`, src/callback.c) and it is looked up in the canvas wheel table
   (`handle_mouse_wheel`), where the default table has no row for it and
   `cadence_style_rc` has the bus index step of the selected pins and labels. On the
   canvas Ctrl-Shift-wheel has no row in either table and nothing moves. Whether the
   two surfaces should follow the viewer is the user's decision.
3. **Alt on the user's screen is not measured.** The binds use Tk's `Alt`, which is the
   modifier that carries the Alt keys in the X server's modifier map; the suite drives it
   as modifier Mod1 and prints a `skip:` line where Tk does not read Mod1 as Alt. On
   Windows, left Alt+Shift (and Ctrl+Shift) can also be the hot key that switches the
   input language or keyboard layout when more than one is installed.
4. **Ctrl-Alt-Shift-wheel does nothing.** The fix agent's choice, for the user to confirm.
5. **The two chords take the strip under the event's own pixel**, while Ctrl-wheel keeps
   reading the pointer mirror. Whether the three older wheel gestures should follow.
6. **Over the legend the chords zoom the strip**, as the three older wheel gestures do
   there (the legend is drawn in the strip).
7. **A drag stands still while Shift or Alt is held**, because a motion with those keys is
   still swallowed (issue 0149); the release ends it where the last plain motion left
   it. Letting the motion through was not asked for and is not built.
