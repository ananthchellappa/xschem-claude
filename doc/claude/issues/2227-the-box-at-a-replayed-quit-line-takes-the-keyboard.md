# 2227 — The box at a replayed quit line takes the keyboard

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-11 fix=taken open=1`

Item RA of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `in-your-form-the-box-at-a-replayed-quit-line-has-no-keyboard-y-n-return-and-escape-do-nothing-there`,
option `build` ("The box at the door takes the keyboard itself"); an open card written at
the end of item C of the first batch (issue 2169). Receipt:
`doc/claude/left_1915_batch/receipts/R12-RA-fix.md`. Suite:
`tests/headless/test_replayed_quit_box_takes_keyboard_2227.tcl`.

## What a designer did and saw

A session's log, given whole to Tools > `Replay action log...` over an unsaved edit, asks at
its quit line (issue 2169): the box `Ask Save`. In the user's own start that box came up
without the keyboard: `y`, `n`, Return and Escape did nothing, the box took clicks only. At
File > `Quit Xschem` picked by hand, with the keyboard in the main window, the same box has
the keyboard.

Why: the log's first line is `xschem library_manager`. It raises the Library Manager, which
gives the keyboard to its list, at once and once more at the next idle moment. The replay
runs its lines with no idle moment between them, so the box of the quit line came up while
the keyboard was in that list, and the window manager gives a new box the keyboard only
when the window it belongs to has it.

## What it does now

A box `Ask Save` takes the keyboard itself, unless the keyboard is in a line of text when
the box is asked (below): when it is on the screen and holds the
grab, and once more at the next idle moment, which comes after the Library Manager's own.
`y` and Return answer Yes, `n` answers No, Escape answers Cancel, as always. As the box
goes, the keyboard is given back to the widget that had it when the box was asked.

So the box of a replayed quit line takes its keys (the card), with two tabs that each hold
an edit both boxes do, and so does every other box of `ask_save` that used to come up
without the keyboard while it was in another window of xschem: File > `Quit Xschem` asked
with the keyboard in the Library Manager's list (after every start in the user's form,
after a replayed session log), the box about a cell's own schematic, File > `Clear
Schematic`. (The first pass built the replayed quit line alone; the second reader showed
the others in the user's own start, and the repair pass took the condition away.)

Measured in the start as typed (`./sky130A/run.sh <bench> --norecent`, off screen, 1366x768
and 1920x1080), with keys pressed by the X server itself: before, the keyboard was in the
Library Manager's list and Return did nothing; now it is in the box, Escape stops the
replay, and Return, `y` and `n` end xschem.

It is `focus` without `-force`, each time: the keyboard is moved between windows of this
xschem, never taken from another program. (`ask_save`, `ask_save_kbd_back`.)

**Not from a line a hand types into (the last pass, ruling 1).** The closing reader typed
on in the Command window after a line that asks (`xschem clear schematic` Return, then
`xschem netlist`): the box took the `n` as No and the unsaved wire was gone; `y` and Return
wrote the file. So when the keyboard is in a widget a hand types text into at the moment
the box is asked (classes `Text`, `Entry`, `TEntry`, `TCombobox`, `Spinbox`, `TSpinbox`:
the Command window's line, a field of a form) the box is as it was before this issue: it
answers to clicks, and every letter typed on goes into that line. Everywhere else (the
Library Manager's list, the sheet, a button, nothing) it takes the keyboard and gives it
back. One test decides it: `ask_save_kbd_in_text`, called once by `ask_save`.

## Limits

- With the cursor in the Command window's line (or any line of text of xschem) a box
  `Ask Save` answers to clicks only, as before this issue; this includes the box of a quit
  line met by `replay_action_log_run <file>` typed there, until the sheet or a menu is
  clicked (rows R1 to R6, real keys).
- The test is the widget's class, as ruled. A text that is only read (the Command
  window's log pane, a viewer) is of class `Text` too: with the keyboard there a box
  answers to clicks as well (by reading; no row).
- The other boxes a Quit can ask (`Save State?` of an ASE-L session, `A simulation is
  running`, `A campaign is running`) are not `ask_save`'s and are as they were. The second
  reader measured `Save State?` at a replayed quit line in the fixture: it has the keyboard
  itself, before and after (Open 1).
- When another program holds the keyboard at that moment the box does not take it; it
  gets it when its window is clicked or chosen, as any window does.
- The keyboard goes back to the widget that had it when the box was asked. At a replayed
  session log that is the Library Manager's list (the log's first line raises that
  window), not the window the designer typed in before the replay.
- A key typed ahead, before the box is on the screen, is not the box's (the second reader's
  measure, before and after).
- Where Tk holds the keyboard nowhere when the box is asked, the box is not given it (a
  `focus` without `-force` is only noted then). Seen once, off screen: a form closed by a
  click that a script generated, right before the box. With a real click on that form's
  `OK` the box had the keyboard and gave it back.
- Not measured on the user's own X server (the look card is the check).

## Open (the user's to decide)

1. OPEN. The other boxes of a Quit (`A simulation is running`, `A campaign is running`):
   where the keyboard is when they come up was not measured, and nothing was built for
   them; `Save State?` has the keyboard itself (the second reader's measure). Options:
   `measure-and-build`, `leave`.
