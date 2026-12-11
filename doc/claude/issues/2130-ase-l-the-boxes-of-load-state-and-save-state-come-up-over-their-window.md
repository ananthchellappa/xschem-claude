# 2130 — ASE-L: the boxes of Session > `Load State` and `Save State` come up over their window

**STAMP:** `v1 claim=fixed tree=86f251d48 stamped=2026-12-10 fix=taken open=2`

Item K of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`boxes-of-load-state-and-save-state-come-up-where-the-window-manager-puts-them` of the batch's
decision page, answered by the user on 2026-12-09 with `over` ("They come up over the session
window (or their dialog) too. As you chose for the box of Results > `Delete…`."). First written
down in the Limits of issue 2069. Receipt: `doc/claude/left_1915_batch/receipts/R11-K-fix.md`.
Suite: `tests/headless/test_ase_state_boxes_over_window_2130.tcl`.

## What a designer did and saw

Session > `Load State` on a session with unsaved changes, a state chosen, `OK`: a small box
titled `Load State` asks

> Discard unsaved edits of this session
> and load glib/bench/ngspice_state1?

(`OK`, `Cancel`). The box was given no place, so the window manager chose one, away from the
session window whose browser had just been answered. Measured on the code before this issue on
the suite's bench at 1920x1080 under openbox: the session window at `+61+92` (884 by 480), the
box (287 by 99) at `+58+786`, below the session window; with the session window at `+301+212`
the box at `+6+24`, in the screen's top left corner (row K2130-L1).

Session > `Save State` with the name of another state typed, `OK`: the box `State
glib/bench/ngspice_state2 exists. Overwrite?` came up the same way: the Save State dialog at
`+201+140`, the box at `+10+795`, in the lower left corner of the screen (row K2130-S1).

## What it does now

- **The box of `Load State` comes up centred on the session window**, above it, whole inside
  the screen, with the keyboard on its `OK` as before. The Load State browser has closed by
  then, so the session window is the window the box stands on. Measured: the session window at
  `+61+92`, the box at `+359+250`; at `+301+212`, the box at `+599+370`.
- **The overwrite box of `Save State` comes up centred on the Save State dialog**, above it,
  whole inside the screen, with the keyboard on its `Cancel` as before: the dialog at
  `+201+140` (319 by 149), the box (383 by 82) at `+169+173`. Both questions of that dialog
  (the state exists; the state exists and is read-only) are placed the same way.
- **Inside the screen first.** With the session window, or the Save State dialog, dragged most
  of the way off the screen's lower right corner, the box is whole inside the screen with its
  two buttons, above its window (rows K2130-L2, K2130-S1).
- **The session window minimized** while the Load State browser is still up, `OK` there: the
  box comes up where the window manager puts it, in view, and the session window stays
  minimized (row K2130-L3). A box that belonged to a minimized window would be minimized with it.
- **The box comes up in front, once, where it is made** (the second reading of 10 December
  2026, its finding F1). A box that belongs to a window is put by the window manager just
  above that window, so UNDER a window that lies over it. `Load State` is answered in the
  browser, which is gone by then: with a second session window lying over the first and used
  after the browser came up, the first cut of this issue made the box wholly under that
  window (on the screen at the box's `OK`, middle and `Cancel`: the other window's table),
  holding the keyboard on its `OK`; one Return dropped the session's unsaved edits and the
  question was never in view. Before this issue the box was in front. Now the box is raised
  once at its making (the box only; the keyboard is not asked for): on the screen at its
  `OK`, its middle and its `Cancel` is the box's own (row K2130-F1, at 1920x1080 and at
  1366x768; in the user's form with the schematic window and with the Waveforms window used
  after the browser came up: the box whole in view both times). The boxes of the Results
  dialogs are made by the same proc and are raised the same way.
- **No button of the box comes up under the pointer** (the same reading, F2). The box is
  centred on the dialog whose `OK` was just pressed, so its own `OK` could lie on that button:
  with the Save State dialog at the screen's left edge, a session whose state was opened
  read-only, and the pointer in the top rows of the dialog's `OK`, the first cut put the
  box's `OK` under the pointer (dialog's `OK` at `+14+582`, box's `OK` at `+14+557`, the
  pointer at `+38+584`), and the second click of a double click answered `… was opened
  read-only. Overwrite it?`: the state was written over. Now, when the pointer would lie in
  the row of the box's buttons (the gaps around them counted in), the box is put higher or
  lower, the shorter way that keeps it inside the screen and on its window, until the
  pointer lies above or below that row (there: the box's `OK` at `+14+547`, the pointer on
  no button; the second click writes nothing: row K2130-P2 at the left edge, the lower left
  and the upper left corner, both sizes). A box whose row is not under the pointer stands
  exactly where it stood, centred (row K2130-P3). One place for every box that is placed
  over its window (`ase::ui::confirm_over`): the boxes of the Results dialogs lie well clear
  of their dialog's buttons and did not move in any row.
- **What the boxes answer is not changed**, read on the disk: at `Load State`, Escape and
  `Cancel` discard nothing and `OK` loads; at `Save State`, Return where the keyboard starts
  writes nothing and `OK` writes the state; the Save State dialog closed with its box up takes
  the box with it (rows K2130-L4, K2130-S2, K2130-S3).

Measured under the window manager openbox at 1920x1080 and at 1366x768 (the suite at both
sizes), and in the user's form off screen at 1366x768 (the user's start line): the session
window at `+317+0` (1047 by 546), the box of `Load State` (505 by 108) at `+588+219`, its
middle on the window's middle across and 35 pixels above it down (the menu bar); with the
session window dragged to `+1166+618`, the box at `+859+604`, whole inside the screen. The Save
State dialog came up at `+983+579` (381 by 164) there, and its box (625 by 88) at `+739+617`:
whole inside the screen, 122 pixels left of the dialog's middle, because the dialog stands
at the screen's right edge.

## The cause

`ase::ui::load_state_ok` and `ase::ui::save_state_ok` asked through `ase::ui::confirm` without
naming the window that asked, so the box was left to the window manager. They now name it (the
session window; the Save State dialog), and `ase::ui::confirm_over` places the box as it does
for the Results dialogs since issue 2069. The two defects of the first cut came with the
placing: a box tied to its window (`wm transient`) is stacked just above that window and no
higher, and a box centred on a dialog can have a button where the dialog's button is.
`ase::ui::confirm_over` now raises the box once after showing it, and asks
`ase::ui::confirm_off_pointer` (figures: `ase::ui::confirm_clear_y`) for a place whose row of
buttons is off the pointer.

## Limits

- The box of `Load State` now belongs to the session window for the window manager, and the
  overwrite box to the Save State dialog: each stays above its window, and is minimized and
  brought back with it, unanswered (row K2130-L5, under openbox). Before, a box left up
  stayed on the screen when the session window was minimized, and lay under the session
  window when that came back (Open 2).
- With the session window minimized when the browser's `OK` is pressed, the box is placed by
  the window manager, as before.
- The session window has a menu bar, which the box has not: the box stands a menu bar's height
  above the session window's middle.
- The frame around the box is taken to be the frame the window manager put around the window
  it stands on (issue 2069). The user's own X server was not measured.
- The box of `Load State` still starts with the keyboard on `OK`: Return there discards the
  session's unsaved edits and loads (Open 1).
- The box is raised once, at its making. A window raised over it afterwards covers it, as it
  covers any window; the session window (or the dialog) raised brings the box back in view,
  above it.
- The pointer is kept off the ROW of the buttons, not off each button: with the pointer in
  the gap between `OK` and `Cancel` the box is put higher or lower too. Where no place is
  free (the box cannot go up or down inside the screen and on its window) it stays where it
  was. A box the window manager places (the session window minimized) is not asked.
- After the box went up, the pointer can lie on the lower edge of the box's frame (the
  window manager's): a click there reaches no button.
- The clicks of rows K2130-F1 and K2130-P2 are generated (the pointer is put there, the
  press and the release are Tk's); "the second window used" is a raise and the keyboard given
  to it. A click that passes the X server and the window manager was not made; the user's own
  X server was not measured.

## Open (the user's to decide)

1. Whether the box `Discard unsaved edits of this session and load …?` should start with the
   keyboard on `Cancel` too, as the two boxes of the Results dialogs do since issue 2132 and
   the overwrite box of `Save State` always did. Measured by the second reader: ONE Return at
   this box drops the session's unsaved edits (a run directory typed before was gone), before
   this issue and after it. With the repair above the question is in view first, as it was
   before this issue; the Return is still enough.
   ANSWERED on 2026-12-10 (`cancel`) and built as issue 2186: the box starts on `Cancel`.
2. Whether the box of `Load State` should stay above the session window (built: it is the
   window the box stands on) or be free of it, so that it stays up when the session window is
   minimized after the box came up. Row K2130-L5 pins the built choice: answered `free`, that
   row turns and is rewritten with the answer.
