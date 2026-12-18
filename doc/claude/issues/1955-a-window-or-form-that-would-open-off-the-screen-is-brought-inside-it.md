# 1955 — A window or form that would open off the screen is brought inside it

**STAMP:** `v1 claim=fixed tree=0104ce013 stamped=2026-12-07 fix=taken open=7`

One card of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the user on
the morning of 2026-12-07 (`edit-properties-off-screen`, option `inside`) and built in its sixth
round (a first cut, and a second pass after the second reader,
`/home/analog/gbs15/driver/verify6_G.md`). Receipt:
`doc/claude/left_1915_batch/receipts/R6-G-fix.md`. Suite:
`tests/headless/test_window_opens_inside_screen_1955.tcl` (registered, both arms).

**A look on the user's own screen is owed** (see "Not measured"): nothing here can stand in for
a Windows X server with two monitors and a task bar.

## What a user did and saw

A file of window positions (`~/.xschem/geometry`) saved on a large screen, then XSCHEM started on
a 1366x768 screen. The main window opened where it had been on the large screen, 1307x1040 at
+844+183, most of it past the right and the lower edge. With an instance selected and the
pointer at the right edge of the screen, `q` opened `Edit Properties` at +1305+502: 7 % of the
form on the screen, `OK` not on it (the second look at issue 1943). The form had to be found
and dragged before it could be answered.

Three causes, by proc:

- `set_geom` gave a saved place back to the window as it was saved when the place BEGINS on the
  screen, however far past the edge it ends.
- `set_geom` did not use a saved place that begins past the screen, or close to its right or
  lower edge, at all: the window stayed where it was, and when it was closed `store_geom` wrote
  that other place over the saved one.
- `slickprop::edit_form` (`Edit Properties`) puts the form a little left of and above the
  pointer and never asked where the screen ends. The other forms that open by the pointer did
  the same: `schpin::edit_form`, `text_line_slick`, `text_line_legacy` (`q` with nothing
  selected), `enter_text`, `ask_save`, `alert_` (the Reload and Overwrite questions),
  `property_search`, `attach_labels_to_inst`, `input_line`.

## What it does now

- **A saved place that is inside the screen is given back exactly as saved.**
- **So is a place that reaches a few pixels past an edge**: up to 16 pixels past any edge
  (`screen_tolerance`). A maximised or snapped window on Windows is saved with its border past
  the edges (7 and 8 pixels were measured, the border at a scale of 100 %; 16 is that border at
  200 %, and less than a title bar or a row of buttons is high). Such a place is the user's.
- **A saved place further past an edge is brought inside, each direction for itself**: a window
  that is too far right is moved left and keeps its height on the screen to the pixel, and the
  other way round. The size is never changed.
- **What is kept free round a window that has to move, and only then**: its frame (a border of 4
  on each side, a title bar of 30, the menu bar by its own height on the screen, one row of 26
  before it is drawn; more where the window manager's frame measures more), a task bar of 48 at
  the lower edge (the figure the ASE-L forms keep, issue 1925), and, where the frame's top
  reads as nothing, a title bar of 30 above the window, so that a window moved to the top edge
  does not have its title bar out of reach. A window that does not move is not touched by any
  of these.
- **A window larger than the screen keeps its top left corner in view.**
- **`Edit Properties` and the other forms that open by the pointer still open by the pointer**;
  a form that would pass an edge at all is moved back just far enough for the whole form, `OK`
  included, to be on the screen above the task bar. A form the program can place before it is
  shown is placed first and shown once; a form that still grows while it is being shown is
  looked at again each time its size changes, for a moment after it appears; a form the user
  drags is never followed. A form opened where the user left it earlier in the session
  (`Edit Properties`, the Calculator, the file dialog, the simulation configuration, the graph
  dialog, the Tcl command window, the hierarchy traversal) has the tolerance of a saved place.
- **What is saved is not changed by this.** A window that XSCHEM brought inside does not
  overwrite the place saved on the large screen when the window is closed or another sheet is
  loaded in it: no place in the file changes. Once the user moves or resizes the window, the
  new place is what is saved (`store_geom`, `::geom_brought_inside`; the note goes when its
  window goes). The file itself is rewritten at every start and every quit, as it always was.
- **A geometry given on the command line (`initial_geometry`) is the user's and is not touched.**

The rule is in `src/xschem.tcl`: `screen_room` (the display as Tk reports it),
`screen_tolerance`, `screen_usual`, `screen_menubar`, `screen_frame`, `screen_axis_inside`,
`geom_inside_screen` (the geometry to ask for instead), `geom_remembered_inside`, and
`place_inside_screen` with `place_inside_screen_grew` (for a form that is built and has its
place).

**Since issue 2155 (10 December 2026)** the test for "inside" counts what the window manager
draws round the window, where the place a window reports is its frame's corner: a form whose
frame passes an edge at all is moved, also when its own height at that place would still
fit (the band of a title bar's height that this issue left). Where the frame reads as
nothing the test is as described here. And the `Info window` goes through the rule each time
it comes up (issue 2156).

## Which windows go through it

| window | where its place comes from | before | now |
|---|---|---|---|
| main window, a second schematic window, a detached tab, the Waveform Viewer | `geometry` file, `set_geom` | as saved, however far past the edges; a place that begins past the screen not used and then overwritten | inside; the saved place kept |
| Calculator | the place it had earlier in the session, `calc::restore_layout_body` | as it was | inside |
| `Edit Properties` | by the pointer, or where the form was left earlier in the session | past the edge when the pointer is near it | inside, `OK` in view |
| the forms for a pin, a text, a wire, a shape; `q` with nothing selected; the text editor form; the "unsaved changes" question; the Reload and Overwrite questions; the search and attach-labels forms; a one-line question | by the pointer | past the edge when the pointer is near it (a window manager moved some of them itself; with none they stayed there) | inside |
| file dialog, simulation configuration, graph dialog, Tcl command window, hierarchy traversal | where the user left it earlier in the session | as left | inside when left more than the tolerance past an edge |
| ASE-L session window, OP Analyzer, Command window, Results Display Window | no saved place: the window manager places them | on the screen | unchanged |
| ASE-L forms | their own rule (issue 1925: `ase::ui::fit_room`, `ase::ui::campres_onscreen`) | on the screen | unchanged |

## Not measured

- **The user's own X server.** The places it saved for maximised windows (`+0+24`, `+2560+23`)
  say that it reports the window's own area, the title bar above it; Xvfb with openbox reports
  the frame. The top margin is built for that reading and measured only on Xvfb with no window
  manager, where the frame reads as nothing too. Whether the title bar of a window moved to the
  top edge can be reached there, and whether a form lifted from the lower edge clears the task
  bar, needs a look on that screen: a window taller than the screen, and `Edit Properties`
  opened with the pointer at the top edge and at the lower edge over the task bar.
- **A second monitor as such**: the seam between two monitors and two monitors of different
  heights. The rule reads the display as Tk reports it (the virtual root where the window
  manager has one, else the whole X screen); two monitors shown as one X screen are one room,
  so a window on the second monitor is inside and stays. One flat Xvfb screen stood in for it.
  A window between two monitors of different heights can be inside that box and still have a
  part where no monitor is: Tk does not say where the monitors are.
- A window manager whose title bar is taller than 30 pixels; a display scaled so that a window's
  border is wider than 16 pixels.

## Limits

- **`Edit Properties` is still shown at its place by the pointer and moved a few milliseconds
  later** when it has to move: its own code shows the form to size its field area before the
  size is known. Hiding it until it is placed lost the place by the pointer (the form opened
  at the top left corner), and was taken out again. The forms that are not on the screen yet
  when the rule looks (the questions, the one-line and pin forms) are placed first.
- **A move made from outside the program is saved as the user's**: a window manager that moves
  the window by itself after XSCHEM placed it, or a tool that asks it to, changes the place
  the same way a drag does, and quitting then writes it.
- A form that grows later than a moment after it appeared (a section the user opens) is not
  followed by this rule; that is issue 1925's ground for the ASE-L forms.
- A window whose size is counted in grid units is given back as it was left.
- Not through the rule: the readout that follows the pointer in a graph (`.measure`: no
  buttons, 10 pixels right of the pointer), the symbol chooser (`.ins`, which has its own
  test), `alert_` given a fixed place, the startup quiz (its own clamp), the Waveform Viewer's
  own dialogs. `enter_text_legacy` and `edit_prop_legacy` have no caller.
- The OP Analyzer window was not opened (the bench holds no transistor at its top); its code
  sets no place.

## Open (the user's to decide)

1. **How far past an edge counts as off the screen**: 16 pixels, on every edge, for a saved
   place and for a place the user left a form at; nothing for a form the program places by the
   pointer. The alternatives: any pixel (the first cut), or only when the title bar cannot be
   reached or a button is out of view.
2. **A place that begins within 100 pixels of the right or lower edge** was not used before
   this round (the window stayed where it was) and is now used, brought inside, also on the
   wide display.
3. **A place on a second monitor is brought inside on a single screen**, and its saved entry is
   kept. The alternative: leave the window where the start put it and only keep the entry.
4. **A window larger than the screen is not made smaller.** It keeps its size and its top left
   corner; its status bar is past the lower edge until the user resizes it. (Since issue 2339
   the main window is cut to the screen when it is restored; the saved size stays in the file.)
5. **The margins**: a task bar's height at the lower edge on every display (also one with no
   task bar), a title bar's height at the top where the frame reads as nothing.
6. **A form by the pointer near an edge no longer has its first field under the pointer**: it is
   moved back by what it takes to show the whole form.
7. **A form or the Calculator left far past an edge on purpose** is brought inside at its next
   opening in the session.
