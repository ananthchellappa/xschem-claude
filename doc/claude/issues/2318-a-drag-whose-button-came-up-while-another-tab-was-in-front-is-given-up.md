# 2318 — A drag whose button came up while another tab or window was in front is given up (it was left under way, and the next click put the object down)

**STAMP:** `v1 claim=fixed tree=41075414a stamped=2026-12-21 fix=taken open=3`

A press on an object begins a move that the button carries (with Shift a copy). When code
of the program brought another tab or another schematic window to the front before the
button was let go, the release was carried out for the window in front, and the tab of the
drag was left with a move under way and no button down: back in that tab the object
followed the pointer, and the next click put it down. Now the tab of the drag gives the
move up, as Escape does, before it carries out the designer's next press, release or
pointer step in it, and says so once. A selection box left the same way is taken down
there too. Suite: `tests/headless/test_held_drag_given_up_when_let_go_elsewhere_2318.tcl`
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

A selection box drawn with the button down, with the same door between the press and the
release: back in the tab the box followed the pointer with no button down, and the next
click ended it and **selected what the box held** (`xschem select_inside …` in the log).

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
(`xctx->drag_elements`) and the move's bit stay up in a tab that is not in front. The
same holds for a selection box and its bit.

## What it does now

- When the left button comes up, every OTHER tab and schematic window that holds a move or
  a copy begun by a press, or a selection box, is noted: its button came up while it was
  not in front.
- A tab so noted gives the drag up before it carries out the designer's next press,
  release or pointer step in it: the object is back in its place and still selected, no
  undo step is left, the sheet is not marked as edited where it was not, and the session
  log gets no line, as Escape writes none for a drag. One sentence in the status line and
  the Command window says it:
  `Move given up, as Escape does: the button was let go while this sheet was not in front`
  (`Copy given up, …` for a copy that a held button carried). The sentence names no
  sheet: it is said in that sheet, and two tabs can hold sheets of one name.
- The press, the release or the pointer step that set the give-up off is then carried out
  as a plain one: a click that follows puts nothing down.
- **A key sets no give-up off.** A key as the first step back does what that key does in
  the middle of a held drag since issue 2304, and the note stays up until the next press,
  release or pointer step:

  | the first step back | at the key | at the pointer step after it |
  |---|---|---|
  | `u` | the move is given up; no edit made before the drag is taken back, no line of an undo in the log, the title as it was | nothing more, nothing said |
  | Shift-U | the move is given up; an edit taken back before the drag does not come back | nothing more, nothing said |
  | Escape | the move is given up | nothing more, nothing said |
  | Shift-R | the turn goes to the move in hand, which stays in hand | the move is given up, the device back and unturned, the sentence once |
  | a key that moves the view (Right) | the view moves, the move stays in hand | the move is given up, the sentence once |

  A key that finds the note up and nothing of the drag left (the key before it gave the
  move up) takes the note down and is carried out as it is: `u` and then `m`, the pointer
  at rest, take the device in hand as a move by its key, and the pointer step after it
  gives nothing up.

- **A drag given up while its button is still down** (Escape, `u`, Shift-U, a door), with
  the button then let go in another tab or window: no move is left there to note, and the
  held drag's mark goes down at that release, as it goes down at a release in its own tab
  since issue 2304. Before, the mark stayed up in the drag's tab until the next press of
  the left button there, and a move taken in hand by `m` meanwhile was a held drag: a
  click in another tab or window noted it, and at the designer's next step in its tab it
  was given up with this issue's sentence, though no button was let go under it; a wheel
  notch put it down.
- **The same when a box of the program takes the release** in the drag's own tab (a held
  drag given up by Escape with the button down, Control-w with unsaved work, the button
  let go under the question, Cancel): no release reaches the sheet. The held drag's mark
  goes down at the sheet's next press, release, pointer step or key whose own state shows
  the left button up. Before, it stayed up until the next left press there, and a move or
  a paste taken in hand meanwhile was put down by a wheel notch, the sheet marked as
  edited. While the button is still down the mark stays, so that the pointer draws no
  selection rectangle.
- A selection box so noted is taken down at the same step, as Escape takes a box down:
  nothing more is selected, nothing is said, and the next click is a plain click. What
  the box had taken by then stays selected, and with the session log on the log gets the
  box's line there, so that the log given again ends with the same selection.
- The unselect box that its key puts up (Shift-D and a click) is not such a box: no
  button holds it, it follows the pointer until its click. It is not noted and stands.
- A visit of the program to another tab or window that comes back while the button is
  still down leaves the drag whole, as before: no release was seen elsewhere.
- The keys that change the tab give a held drag up at the key and change no tab, as since
  issue 2304.
- Nothing changes for a tab that loses the front with nothing in hand, and nothing for
  what waits for a click by design (the table under Limits).

## What is built (`src/callback.c`, one field in `src/xschem.h`)

- `held_drag_release_elsewhere()`, called by `callback()` at every release of the left
  button: for each context of `get_save_xctx()` other than the current one that holds a
  drag begun by a press with a move or a copy under way, or a selection box that is
  neither the band of a pick mode nor the unselect box by its key (`DESEL_AREA`), it
  raises the mark `xctx->drag_let_go_elsewhere`.
- `held_drag_let_go_watch()`, called by `callback()` for an event that is not nested in
  another one, beside `stretch_wait_watch()`: with the mark up and the event a button
  press, a button release or a pointer step, it takes the mark and the held drag's own
  mark (`xctx->drag_elements`) down. A move or a copy that the drag still holds is given
  up through `door_gives_up_in_hand()` (Escape's road, `abort_operation()`) and the
  sentence said through `door_gave_up_say()`; a selection box is taken down by
  `abort_operation()` and `rect_line_given_up()`, as `escape_terminal()` does for a box.
- The held drag's mark comes down with the note also where the move is gone already (a
  door or a key gave it up first): left up, it made the next move by its key a held drag
  for a wheel notch, whose release put the move down.
- `held_drag_release_elsewhere()` also takes the held drag's mark down in every other
  context that holds it with no move or copy under way (the drag was given up while its
  button was down): there is one left button, and it is up.
- `held_drag_let_go_watch()` is given the event's state and, before it asks for the note,
  takes the held drag's mark down when no move or copy is under way and the event (a
  button press, a button release, a pointer step, a key press) shows the left button up.
- A key press with the mark up and no move, copy or box under way takes the mark and the
  held drag's own mark down and gives nothing up; the key goes on as it is. Without it a
  move taken in hand by its key right after the key that gave the drag up was given up at
  the next pointer step, with this issue's sentence.
- The mark is reset where a context is made (`src/xinit.c`, beside `drag_given_up`).

The give-up is carried out in the drag's own window at the designer's own next step there,
and not inside `switch_tab()` or `switch_window()` at the moment the front changes. Two
reasons. The program's own code visits another context and comes back in one step while a
button may be down (a Waveforms window that reads its data again, ASE-L): a give-up inside
the switch would take a drag out of the designer's hand that goes on today (the fifth line
of the first table). And the give-up draws, which it can only do with its own window in
front. Until the designer's next step in that tab the move is still under way there, out
of sight; the doors that write or close a sheet (Save, Netlist, closing the tab, Quit) give
a move in hand up themselves before they act, so none writes a half-moved sheet meanwhile.

A key is not in the watch's list because the key itself goes on after the watch: with the
move given up by the watch first, `u` took back the edit made before the drag and a turn
key turned the device where it stood.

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
  | a rectangle after its key and one press | goes on | stores the rectangle |
  | the unselect box by its key (Shift-D and a click), a click made in the other tab | still stands and follows the pointer | ends the box; what was selected after its steps stays selected |

- **After a drag given up with its button down and let go elsewhere**, measured with the
  X server's own pointer and keys, the same before and after: a paste taken in hand stays
  in hand through a click in the other tab; a wire being drawn goes on; a second drag by a
  held button is put down at its release. A copy taken in hand by its key and carried to
  another tab by the tabs' own buttons is put down THERE by the click in that tab's sheet:
  that sheet gains the device, selected, and is marked as edited. Back in the first tab
  the copy still in hand there and its selection end at the pointer's return, with no
  sentence of a give-up (`handle_enter_notify()`). That is the copy between tabs as it is meant, with or
  without a drag before it, and not this issue's note. Not changed.
- **A box that takes no release.** A box of the program that does not hold the pointer
  (measured: a refusal box, the property form, the file chooser of File > Open) lets the
  release through to the sheet, and the mark goes down there as in the drag's own tab, as
  before. The question of a close (`Ask Save`) holds the pointer and is the box of rows G.
  The same question at a new sheet (Control-n) and at quit (Control-q), and the question of
  a reload (Alt-s), hold the pointer too: the fault was the same after them, and the mark
  goes down the same way.
- **A key bound through `key_binding`** (a key the designer gave another meaning with
  `replace_key` in the startup file) reaches the engine with the state of its new meaning,
  without the button's bit. Pressed while the button of a held drag given up by Escape or
  by `u` is still down, it takes the mark down. The pointer then draws a selection
  rectangle from the press point, and the release replaces the selection by what the
  rectangle holds, with the rectangle's line in the session log. Nothing on the sheet is
  changed and the sheet is not marked as edited. Without the key press among the watch's
  events the mark stayed and no rectangle was drawn.
- **A release lost while the move is still under way: not built.** Measured with a box of
  a probe's own timer raised over a held move (no key of the program was found that
  raises a box and leaves the held move under way): the box takes the release, the move
  stays in hand with no button down, and the next wheel notch puts it down, the sheet
  marked as edited, nothing said. As before this issue: the watch stands back while a
  move is under way.
- **The other tab, with the button still down: not built.** The tab that came to the
  front takes the held pointer for its own: a pointer step there draws a selection
  rectangle. Measured with the X server's own pointer, three things follow. The release
  there selects what that rectangle holds in the tab that came (a wire, in the scene
  driven). Its line goes into the session log with no line of a change of tab before it.
  And the box that was left in the first tab loses its own line: the record of a box for
  the log is one for the whole program, the rectangle of the tab that came takes it, and
  back in the first tab the box is taken down with no line, so the log given again ends
  with nothing selected where the session has what the box had taken. No data is touched.
- **The unselect box by its key, and a click in another tab: its line in the log.** The box
  stands through such a click and its own click then leaves selected what it left (row
  B2), but with the session log on its line is not written: the log holds what was
  selected before the box and, given again, ends with that whole selection. Measured the
  same before this issue; in one tab the line is written. The record of a box for the log
  is one for the whole program, and the click in the other tab is a whole click of its
  own there. Selection only. Not built.
- **The band of a pick mode** (a selection box drawn while a pick is on) is not noted: the
  pick's own cure at the next press takes it down. No row.
- **A release that arrives while another event of the same window is being carried out**
  is not lost: measured with that window's busy count up, the release is carried out and
  the object is put down as a drag does. The watch is passed over for such an event.
- **After a key gave the move up as the first step back** the note and the held drag's
  mark stay up until the next key, press, release or pointer step in that tab. Measured
  for what can come in between with none of the four: a typed `xschem move_objects` and
  the menu's Move only arm a move that waits for its click; the pointer step that follows
  takes the note down, gives nothing up and says nothing, and the click that begins the
  move is a press, which the watch sees first.
- **Where the button was let go.** Driven with the X server's own pointer: on the other
  tab's sheet, exactly on the tab row, outside every window, over the Command window, over
  the Results window, in a tab the program made and in a separate schematic window; each
  ends given up. Over a Waveforms window and an ASE-L window it was not driven.
- **The designer's own pointer going into another schematic window with the button down**
  is no door of this fault. Driven after the change with the X server's own pointer, with
  tabs and with separate windows as the setting: the pointer's steps and the release stay
  with the window of the press, and the release puts the object down there as a drag does
  (`xschem move_objects 390 -180 kissing stretch deselect` under that window's line in the
  log). No row; not measured on the binary before the change.

## Rows

`tests/headless/test_held_drag_given_up_when_let_go_elsewhere_2318.tcl`; every row but the last needs a
display; the rows T, V, K, M and G need the X server's own pointer and keys; the rows R need the
session log.

| row | what it holds |
|---|---|
| D2318-T1, T2, T3 | the X server's own pointer: the second tab raised by the program; a tab made by the program; a separate schematic window made current by the program. The button is let go there; back at the bench's tab the move is given up at the first pointer step, `RD` in its place and selected, one sentence; the next click puts nothing down; `u` takes back the edit made before the drag |
| D2318-V1 | a visit of the program to the second tab that returns while the button is down: the drag goes on (as before) |
| D2318-V2 | Control and Tab while the button is down: given up at the key, no tab changes (as before) |
| D2318-K1 to K5 | the first step back is a key of the X server: `u`, Shift-R, Shift-U, Escape, Right (the table above) |
| D2318-K7 | `u` and then `m` with the pointer at rest: a move by its key, left in hand by the pointer step after it, put down by the click |
| D2318-K6 | the first step back is a press of the X server's left button where the pointer stands: given up at the press; the press and its release put nothing down |
| D2318-M1, M2, M3 | a held drag given up while the button is down (M1 Escape, M2 `u`, M3 a door), the second tab raised by the program and the button let go there: back at the bench's tab the held drag's mark is down; `m` takes the device in hand, and after a click in the second tab's sheet and the way back by the tabs' own buttons the move is still in hand, nothing said |
| D2318-M4 | the same after Escape, then `m` and a wheel notch in the bench's tab: the move stays in hand, nothing put down |
| D2318-M5 | the same with a separate schematic window made current by the program and a click in that window's sheet |
| D2318-G1 | unsaved work, a held drag given up by Escape with the button down, Control-w, the button let go under the question, Cancel: the mark is still up after the box; after two pointer steps on the sheet it is down; `m` and a wheel notch: the move stays in hand |
| D2318-G2 | the same with the pointer at rest after the box: `m` is the sheet's first event and takes the mark down; the wheel notch leaves the move in hand |
| D2318-G3 | the same with a paste by Control-v after the box: it stays in hand at a wheel notch |
| D2318-G4 | a held drag given up by Escape and the button NOT let go: through pointer steps, a key, a wheel notch and more steps the mark stays up and the pointer draws no selection rectangle; the release takes the mark down |
| D2318-C1 | the door of T1 by events handed to the canvas |
| D2318-C2 | a copy that a held button carries: given up, the sentence says Copy, the next click puts no copy down |
| D2318-C3 | the bench's tab comes back while the button is still down: the drag goes on (as before) |
| D2318-C4 | after the give-up a move by its key is no held drag for the wheel |
| D2318-C5 | after the give-up the next drag by a held button is put down at its release |
| D2318-C6 | the first step back is a release of the left button: given up at it, nothing put down |
| D2318-C7 | the first step back is the netlist's door, which gives the move up itself; after a pointer step a move by its key is no held drag for the wheel |
| D2318-B1 | a selection box over `RD` and its labels, its release in the other tab: taken down at the first pointer step back, nothing selected, the next click selects nothing |
| D2318-B2 | the unselect box by its key, a click made in the other tab: back, the box still stands after a pointer step, and the click that ends it leaves selected what was selected after its steps |
| D2318-B3 | `R1` selected, then a box that has taken `RD` and its labels by the time its button comes up in the other tab: taken down at the first pointer step back, what it had taken stays selected; the log holds the box's line, and given again it ends with the session's selection |
| D2318-N1 | a move taken in hand by its key waits for its click (as before) |
| D2318-R1, R2, R3 | the lines the session log gained in T1, T2 and T3, given again: no line of a move, and the replay ends as the session did |
| D2318-H1 | the suite leaves the test home and the X server's pointer as it found them |

Red first, on the binary before the first change: T1, T2, T3, C1, C2, C4 and C5 on the
display arm, and R1, R2, R3 with them where the session log is on. Red on the binary with
a key in the watch's list: K1 to K5, C7 and B1 (and, for the sentence's wording alone, the
rows that read it). V1, V2, C3 and N1 hold what goes on as before. B2 is red on the
source that took the unselect box down; B3 is green there and red without the call that
writes the box's line. M1 to M5 are red on the binary before the mark came down at a
release in another window; G1, G2 and G3 on the binary before the mark came down at an
event that shows the button up. G4 holds what goes on as before.

Each line taken out or changed turns rows red. The lines of the table down to the key's
arm were run on the source before the unselect box was passed over, on the display arm;
the lines below it on the source as it is, with the session log on; the last five lines on
the source as it is, on the display arm.

| the change | rows red |
|---|---|
| a button press out of the watch's list | K6 |
| a button release out of the list | C6 |
| a pointer step out of the list | T1 T2 T3 K2 K5 C1 C2 C4 C5 B1 |
| a key press put into the list | K1 K2 K3 K4 K5 K7 |
| the arm of a key press that finds nothing of the drag left, out of the watch | K7 |
| the held drag's mark taken down only where the watch itself gives up | C7 |
| the box out of the note's condition | B1 B3 |
| the box's arm out of the watch | B1 B3 |
| the call of `rect_line_given_up()` out of the watch | B3 |
| the unselect box by its key no longer passed over, in the note and in the watch | B2 |
| the same in the note alone | none |
| the line of `held_drag_release_elsewhere()` that takes the mark down, out | M1 M2 M3 M4 M5 |
| that line takes the mark down whatever is under way | T1 T2 T3 K2 K5 K6 C1 C2 C4 C5 C6 |
| the line of the watch that takes the mark down at an event with the left button up, out | G1 G2 G3 |
| that line without its test of the button's bit | G1 G2 G3 G4; K7, C2-escape and C4-escape of `test_mid_drag_other_button_turn_or_key_2304.tcl` |
| a key press out of that line's events | G2 G3 |

The unselect box is passed over at two places, the note and the watch, and either alone
holds row B2: with the note's test out the box is noted, and the watch takes the note down
and leaves the box. The reset of the mark where a context is made and the exception for
the band of a pick mode have no row. Row B3 needs the session log for its line and its
replay; with no log it holds the selection alone.

## Open

1. **Where the give-up is carried out.** Built: at the designer's next step in the drag's
   own tab, after the button was seen to come up elsewhere. The other way is inside the
   switch, at the moment the tab loses the front. Recommended: as built, for the two
   reasons above; the cost is that the tab holds the move, out of sight, until the designer
   is back in it.
2. **The selection rectangle in the tab that came to the front** with the button still
   down (the second limit, with its three things: it selects there, its line stands in the
   log under no change of tab, and the box that was left loses its line). Recommended: a
   held pointer that a tab did not get the press of draws nothing there, which closes all
   three; small, its own item.
3. **A tip of the day.** None added: the behaviour is not one a designer looks up.
