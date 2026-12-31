# 2448 — The three placing forms: the points left after 2378, 2399 and 2430

**STAMP:** `v1 claim=fixed tree=5c4f01a34 stamped=2026-12-31 fix=taken open=2`

Create Instance, Add Wire Label and Add Pin put a thing in hand in the window they were opened
from. Three issues before this one gave them that rule; the readings beside them left a list of
smaller faults. This file is that list, each point measured by the pointer of a display of its
own on the code before the change, and what was done. Suite:
`tests/headless/test_three_forms_the_rest_2448.tcl` (registered, both lists).

## The points

| | what a designer did and saw | before | now | rows |
|---|---|---|---|---|
| 2 | a move rides in one window, the pointer comes back into the form's window: the form's thing is in hand there | the two gestures shared one record in the engine; two moves taken in turns laid a wire that put a pin of another resistor on another net, with no word | the thing comes in hand in the form's own window, where nothing is carried; each window has its own record and the move ends as it would alone | B, A |
| 3 | a window closed with a thing in hand, or a press in another window meanwhile | the engine wrote a line about its own bookkeeping (`re-armed while a prior gesture was still armed`) | the state behind it is gone, and with it the line | A |
| 4 | a log given by a typed line or a script with a symbol in hand | that symbol stayed on the sheet as a device the session never had | what is in hand, in any window or tab, is given up first; the form says `placement paused`, the Command window says one line | H4 |
| 5 | a net label put on a wire with no name, saved; the log given again, saved | the two files differed in that wire's `lab=` | the replayed line reads the nets as the live click does: the files are the same | H5 |
| 6 | the Library Manager's Place symbol after the pointer crossed another window | the symbol went to that window and nothing said so | the same window; the Library Manager's line names its sheet | M |
| 7 | two devices put down one after the other | the engine wrote a line about its own check (`INVARIANT (P1)`) | a pin that was just put down is not counted as one that changed its net | H7 |
| 8 | the form's sheet closed, or another tab in front | the form grew as wide as its sentence, over the window beside it | the sentence wraps within the form; a form dragged short keeps its buttons | D |
| 9 | the right button held as the click that pays what the form owes, a left click meanwhile | the release of the right button put a second thing down | one click, one thing, the next in hand; also with nothing owed, whichever button goes down first | R, Q |
| 10 | another tab in front while a form is placing | its line went on saying `placing ...` | it says that another sheet is shown, and `placing ...` again when its tab is back; the thing stays in hand | S1, S2 |
| 11 | the pointer comes into the sheet and is at rest at once | the first click was used up | it puts the thing down | C1 |
| 12 | Escape at the place the pointer came in at, then a click there | the click was used up with nothing in hand | it selects | C2 |
| 13 | a typed line that brings the form's tab in front | the line kept the reason of before | it says how to go on (`click once in this sheet or ...`) | S3 |

(Point 1, two forms up in one window, is issue 2430.)

## How

- `Xschem_ctx` holds the record of a gesture (`fluid_gesture`; `fluid_gesture_make()`,
  `fluid_gesture_drop()`, src/move.c): one for each tab and window, made and freed with it. The
  check after a move (`fluid_check_move_invariants()`) leaves out the pins of what a placement
  has just put down (`fluid_pin_is_new()`).
- `replay_action_log` calls `xschem give_up_under_way save` before the first line where a
  symbol, a text, a pin or a paste is in hand, inside the
  part that writes nothing to the session log.
- `xschem instance ... selected` calls `prepare_netlist_structs()`, as the live placement does
  when the thing is taken in hand.
- The right button's press begins a zoom box (src/callback.c). A left click with a thing to be
  placed in hand no longer ends that box in the place of the drop, and the right button's
  release puts nothing down.
- `formplace::press` and `formplace::under` keep a list of the buttons that are used up.
  `formplace::enter` takes the place the event reports; a motion elsewhere forgets it, and a
  press asks whether a thing is still in hand.
- `formplace::look_soon`, called by `housekeeping_ctx` at every change of the current sheet,
  runs `formplace::look` once when idle. `formplace::say_no` writes a sentence of refusal and
  wraps it, at the same width while refusals follow each other.

## Clicks and keys

Counted for each form by the rows K, on the code before and after: the form's key, a name, one
click for each thing. The same. After a pointer that comes in and stops at once (C1), one click
fewer. After a log is given again with a symbol in hand, one act more: a click brings
Create Instance's symbol back; Add Wire Label and Add Pin wait for their key or an edit of the
name, as their line says.

## Limits

- **`source <log>`** gives nothing up: it is Tcl's own command. A symbol in hand stays on the
  sheet there, as before.
- **A move or a copy on the pointer** when a script or a typed `replay_action_log <file>` gives
  a log stays as issue 2303 left it: it makes no device of its own.
- **A copy on the pointer in one window while a form's thing, or a paste, is in hand in another**: a replay
  gives up the other thing, and the copy is gone, with no word, when the pointer comes back to its
  sheet. The sheet is as it was; the copy is taken again with `c`. A move is not touched.
- **A tool that only waits for its first click** when a script gives a log waits on, as before
  (issue 2303 has the menu's door end it).
- **Point 2, what it could do to a net**: a resistor moved in one tab while another was moved in a
  second tab, in turns, ended with a wire that put a pin of another resistor of its sheet on another net (row
  B4, found by the second reader). A symbol put in hand, or put down, in another tab during one
  move changed no net (rows B1 to B3).
- **A form made wider or narrower by hand while a refusal stands** wraps the next refusal at the
  width the first one had, until a line that is no refusal stands.
- **A box dragged with the right button** and then a left click with a thing in hand: the click
  ends the box, as before.
- **A pointer that jumps** (a program moves it) to its place of rest in one step is still held
  back for that one click: the place it came in at is the place it rests at.
- **The other sentences of a form** (a long cell name) stay on one line and widen it, as before.

## Open (the user's to decide)

1. **The form's thing while a move rides in another window** (point 2). Built: with the pointer
   back in the form's own window it is in hand there. The other way: nothing is put in hand in
   any window until the move is put down, which costs a click where it costs none now.
2. **The Library Manager's Place symbol** (point 6). Built: the window rule stays, a line names
   the sheet. The other way: the window that was current when the Library Manager was opened.
