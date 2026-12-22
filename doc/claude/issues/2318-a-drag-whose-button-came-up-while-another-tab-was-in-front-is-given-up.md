# 2318 — A drag whose button came up while another tab or window was in front is given up (it was left under way, and the next click put the object down)

**STAMP:** `v1 claim=fixed tree=41075414a stamped=2026-12-21 fix=taken open=4`

A press on an object begins a move that the button carries (with Shift a copy). When code
of the program brought another tab or another schematic window to the front before the
button was let go, the release was carried out for the window in front, and the tab of the
drag was left with a move under way and no button down: back in that tab the object
followed the pointer, and the next click put it down. Now the tab of the drag gives the
move up, as Escape does, before it carries out the designer's next step in it, and says
so once. Suite: `tests/headless/test_held_drag_given_up_when_let_go_elsewhere_2318.tcl`
(registered, both lists).

## What a designer did and saw

Measured on the code before, on a private display under the window manager Openbox, with
the X server's own pointer and keys; the session log on. Two tabs (the bench `tb.sch` and
a second sheet), a press on the resistor `RD` and a drag of two grid steps with the button
left down.

| what came between the press and the release | what the bench's tab held after | the next click in the bench's tab |
|---|---|---|
| the keys Control and Tab, or Control and Right | the drag given up at the key (`Move given up, as Escape does`), no tab changed | a plain click (since issue 2304) |
| the program raised the second tab (`xschem new_schematic switch`, also through the tab buttons' own door) | a move under way, the button up; back in the tab `RD` followed the pointer | **put `RD` down** where the pointer was: `xschem move_objects 170 80 kissing stretch deselect` in the log, the sheet marked as edited |
| the program made a new tab, which came to the front | the same | the same |
| the program made a separate schematic window the current one | the same | the same |
| the program visited the second tab and came back in one step, the button still down | the drag went on | the release put `RD` down as a drag does |
| the pointer went over the tab row with the button down | no tab changed, the drag went on | |

Code of the program that brings a tab or a window to the front without a key or a click
of the designer: `switch_tab()` and `switch_window()` behind `xschem new_schematic switch`,
`create_new_tab()` and `create_new_window()` behind `xschem new_schematic create` and
`create_window` (`src/xinit.c`); they are called by the Waveforms window, ASE-L and the
view toggle (`src/wave_viewer.tcl`, `src/ase_window.tcl`, `src/ase.tcl`,
`src/alt2_toggle_view.tcl`) from timers, file events and the end of a job. None of that
code is changed.

## Why

One cause. The release of the button that carries a drag is carried out by `callback()`
for the window that is the current one when it arrives. That window is no longer the
drag's, so the drag's own END never runs, and nothing else ends it: its mark
(`xctx->drag_elements`) and the move's bit stay up in a tab that is not in front.

## What it does now

- When the left button comes up, every OTHER tab and schematic window that holds a move or
  a copy begun by a press is noted: its button came up while it was not in front.
- A tab so noted gives the drag up before it carries out the designer's next key, press,
  release or pointer step in it: the object is back in its place and still selected, no
  undo step is left, the sheet is not marked as edited where it was not, and the session
  log gets no line, as Escape writes none for a drag. One sentence in the status line and
  the Command window says it and names the sheet:
  `Move given up, as Escape does: the button was let go while tb.sch was not in front`
  (`Copy given up, …` for a copy that a held button carried).
- The click that follows is a plain click.
- A visit of the program to another tab or window that comes back while the button is
  still down leaves the drag whole, as before: no release was seen elsewhere.
- The keys that change the tab give a held drag up at the key and change no tab, as since
  issue 2304.
- Nothing changes for a tab that loses the front with nothing in hand, and nothing for
  what waits for a click by design (the table under Limits).

## What is built (`src/callback.c`, one field in `src/xschem.h`)

- `held_drag_release_elsewhere()`, called by `callback()` at every release of the left
  button: for each context of `get_save_xctx()` other than the current one that holds a
  drag begun by a press with a move or a copy under way, it raises the new mark
  `xctx->drag_let_go_elsewhere`.
- `held_drag_let_go_watch()`, called by `callback()` for an event that is not nested in
  another one, beside `stretch_wait_watch()`: with the mark up and the event a key press, a
  button press or release or a pointer step, it takes the mark down and, if the drag is
  still there, gives it up through `door_gives_up_in_hand()` (Escape's road,
  `abort_operation()`), takes the drag's own mark down and says the sentence through
  `door_gave_up_say()`.
- The mark is reset where a context is made (`src/xinit.c`, beside `drag_given_up`).

The give-up is carried out in the drag's own window at the designer's own next step there,
and not inside `switch_tab()` or `switch_window()` at the moment the front changes. Two
reasons. The program's own code visits another context and comes back in one step while a
button may be down (a Waveforms window that reads its data again, ASE-L): a give-up inside
the switch would take a drag out of the designer's hand that goes on today (the fifth line
of the table above). And the give-up draws, which it can only do with its own window in
front. Until the designer's next step in that tab the move is still under way there, out
of sight.

## Limits

- **What waits for a click by design is not given up.** Measured with the same door (the
  program raises the second tab, a click is made there, the designer comes back), before
  and after, unchanged:

  | in hand in the bench's tab | after the designer came back | the next click |
  |---|---|---|
  | a move taken in hand by its key (`m`) | still in hand, follows the pointer | puts it down |
  | a move typed as `xschem move_objects` that waits for its pick | waits | picks the object up |
  | a wire being drawn | goes on | stores the wire |
  | a copy taken in hand by its key (`c`) | still in hand | puts the copy down |
  | a stretch move that waits (Control and `m`, nothing picked) | waits | a click on nothing cancels it |
  | a selection box whose release fell in the other tab | the box's bit stays up | ends the box, nothing selected, nothing changed |
  | a rectangle after its key and one press | goes on | stores the rectangle |

- **The other tab, with the button still down.** The tab that came to the front takes the
  held pointer for its own: a pointer step there draws a selection rectangle, which the
  release ends. Left as found.
- **The release exactly on the tab row** was not driven; with the pointer over the tab row
  and the button down no tab changes.
- **A release that is lost for another reason** (it arrives while another event of the same
  window is being carried out) leaves a drag under way as before; a key in that tab gives
  it up (issue 2304), and Escape does.
- **The designer's own pointer going into another schematic window with the button down**
  is no door of this fault. Driven after the change with the X server's own pointer, with
  tabs and with separate windows as the setting: the pointer's steps and the release stay
  with the window of the press, and the release puts the object down there as a drag does
  (`xschem move_objects 390 -180 kissing stretch deselect` under that window's line in the
  log). No row; not measured on the binary before the change.

## Rows

`tests/headless/test_held_drag_given_up_when_let_go_elsewhere_2318.tcl`; every row but the last needs a
display; the rows T and V need the X server's own pointer and keys; the rows R need the
session log.

| row | what it holds |
|---|---|
| D2318-T1, T2, T3 | the X server's own pointer: the second tab raised by the program; a tab made by the program; a separate schematic window made current by the program. The button is let go there; back at the bench's tab the move is given up at the first pointer step, `RD` in its place and selected, one sentence; the next click puts nothing down; `u` takes back the edit made before the drag |
| D2318-V1 | a visit of the program to the second tab that returns while the button is down: the drag goes on (as before) |
| D2318-V2 | Control and Tab while the button is down: given up at the key, no tab changes (as before) |
| D2318-C1 | the door of T1 by events handed to the canvas |
| D2318-C2 | a copy that a held button carries: given up, the sentence says Copy, the next click puts no copy down |
| D2318-C3 | the bench's tab comes back while the button is still down: the drag goes on (as before) |
| D2318-C4 | after the give-up a move by its key is no held drag for the wheel |
| D2318-C5 | after the give-up the next drag by a held button is put down at its release |
| D2318-N1 | a move taken in hand by its key waits for its click (as before) |
| D2318-R1, R2, R3 | the lines the session log gained in T1, T2 and T3, given again: no line of a move, and the replay ends as the session did |
| D2318-H1 | the suite leaves the test home and the X server's pointer as it found them |

Red first, on the binary before the change: T1, T2, T3, C1, C2, C4 and C5 on the display
arm, and R1, R2, R3 with them where the session log is on; V1, V2, C3 and N1 hold what
goes on as before and are green on both binaries. The replay rows run in ONE process: the
lines the log gained in a row T are given again by `replay_action_log` on the bench as the
scene found it, with the scene's tabs and window made again first.

Each new line taken out turns rows red (display arm): the note at the release, or the
watch (T1 T2 T3 C1 C2 C4 C5); the test that the noted context is another one than the
current (V1 C3 C5 N1: a drag then dies at its own release); the list of the designer's
own events (T1 T2 T3 C1: a redraw of the window then sets the give-up off); the drag's
own mark taken down (C4); the note taken down (ten rows); the copy's bit in the note's
condition (C2). The reset of the mark where a context is made has no row.

## Open

1. **Where the give-up is carried out.** Built: at the designer's next step in the drag's
   own tab, after the button was seen to come up elsewhere. The other way is inside the
   switch, at the moment the tab loses the front. Recommended: as built, for the two
   reasons above; the cost is that the tab holds the move, out of sight, until the designer
   is back in it.
2. **The selection rectangle in the tab that came to the front** with the button still
   down (the second limit). Recommended: a held pointer that a tab did not get the press of
   draws nothing there; small, its own item.
3. **A release lost for another reason** (the fourth limit). Recommended: leave; a key and
   Escape give it up.
4. **A tip of the day.** None added: the behaviour is not one a designer looks up.
