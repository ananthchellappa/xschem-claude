# 1902 — Direct Plot and Select On Design take clicks only; a drag should take the nets of a rectangle

**STAMP:** `v1 claim=fixed tree=141a01003 stamped=2026-12-03 fix=taken open=0`
Asked by the user on 2026-12-03: in the Ctrl-4 "select signals to plot" mode of a
schematic linked to ASE-L only a click can choose a signal. In Cadence a press and a drag
choose too, and with crossing enabled one stroke across several nets picks them all. In
xschem a rectangle dragged to the left already selects what it crosses, so the same
gesture should pick nets here. "Of course, now, only voltages (nets) can be chosen, not
terminals, but this is expected."

## What is built

In Direct Plot (Ctrl-4, Results > Direct Plot) and in both Outputs flavours of Select On
Design, a press, a drag and a release take the nets of the rectangle:

- dragged to the right, the wires and net labels wholly inside it; dragged to the left,
  every one it crosses. That is the editor's own rule for its selection rectangle and
  follows the same setting (`select_touch`, on unless the user turned it off);
- nets only: a pin and a source inside the rectangle are not taken;
- it only adds: a net that is picked already stays picked;
- the nets are queued top to bottom, then left to right, each once;
- a bus opens its bit dialog, one bus after the other, and Cancel leaves that bus out;
- Escape with the button down cancels the rectangle and leaves the mode up;
- the editor's selection is never touched.

The mode says so when it is entered, and while a rectangle is being dragged the prompt on
the status line says what the release will take.

## The user's rulings (2026-12-03)

1. A bus caught by a rectangle: its bit dialog, as for a click, "ensure that the dialog
   has a button to select all bits". The dialog has one (`All`); row `R9b` of the suite
   pins it.
2. The rectangle works in Select On Design too, not in Direct Plot only.
3. A take-back by click was asked for with it: issue 1903.

## How it is built

- **The engine draws the band and answers the box.** `xschem pick_band start|rubber|end|
  cancel|active` is the area select's own rubber band (`select_rect()`) with the selecting
  taken out: a flag in the context (`nl_probe`) makes the band a probe. `xschem nets_in x1
  y1 x2 y2 [-touch]` answers which wires and net labels a box takes, by
  `select_inside()`'s and `select_touch()`'s tests for those objects, and selects nothing.
- **The mode's left-button slots changed.** The press only notes where it is
  (`ase::ui::sod_down`), the motion with the button held draws the rectangle once the
  pointer has left the press by more than 8 screen pixels (`ase::ui::sod_drag`), and the
  release picks: the rectangle's nets (`ase::ui::sod_rect`), or with no rectangle the
  click, at the point of the press (`ase::ui::sod_up`). Escape goes through
  `ase::ui::sod_esc`.
- **The difference flavour (Alt-Shift-D, issue 1727) is not changed**: one net per click,
  no rectangle, its slots as they were.
- **A rectangle whose release never comes to the mode does not stay.** The press notes the
  window it was made in. Another click mode seized over this one in the middle of a drag:
  the prompt's timer takes the rectangle away. Another window made current under the
  drag: the drag is dead, and the band left in the first window goes at the next press
  there, the mode's or the editor's own (`callback.c`). A band the editor ended itself
  (another button, a command that clears the selection): the release says so.

## What changed for what was there

- **A click is taken at the release, not at the press.** The press cannot know whether
  it starts a rectangle. The click is still read at the point of the press.
- **The motion with the button held is no longer swallowed** (issue 1304's fix): it is the
  mode's rectangle now. What that fix protected still holds and is tested: the editor's
  selection rectangle does not start under the mode, and the selection is not touched.
- **A lock=true wire is taken by a rectangle.** A click on a locked wire with no name is
  still not a pick (issue 0205 is that question); the rectangle asks the engine with no
  lock in the way, since it cannot edit.

- **A net label crossed by its name only was not taken** (the editor's own rule tested a
  label by the small square at the end of its name). Found by the user the same evening
  and fixed for both the editor and this rectangle: issue 1904.

## Tests

`tests/headless/test_sod_rect_1902.tcl` (registered, display arm): the engine's two
commands, the proc by a box, and the gesture through real pointer and key events. Rows of
eight older suites that pinned the swallowed motion, the pick at the press and the old
slot scripts were rewritten to the new contract.

## Open

Nothing.

**Looked at by the user on 2026-12-03**, in the public tree's own xschem on
`sky130_tests_ase/tb_bandgap`: "Looking at new feature implemented - save/plot with
selection rectangle - it works." The look debt `direct_plot_rectangle_1902` is cleared.
What the user found in the same sitting, a label crossed by its name only, is issue 1904.
