# 2345 — two schematic windows take the keyboard from each other in turns when one is at full screen over the other and the pointer picks the window

**STAMP:** `v1 claim=fixed tree=fcc8b7179 stamped=2026-12-18 fix=taken open=4`

Found on 17 December 2026, when the suite of issue 2327
(`tests/headless/test_key_setting_value_in_log_2327.tcl`) was started with a test home
that remembered a small size for the main window. Older than that issue: the code on this
road is `handle_window_switching()` (`src/callback.c`) and `toggle_fullscreen()`
(`src/xinit.c`), and issue 2327 changed only the bar that `toggle_fullscreen()` puts back.
Rows `K2327-W3` and `K2327-W4` of that suite were the first to put a second schematic
window at full screen.

**A hand reached it under openbox** (tried on 17 December 2026, below). **Cured on 18
December 2026 for the road measured** ("What is done now"): the step that let the window go
for a moment no longer does, and the key and the command act on their own window. What your
own window manager or X server does with it is Open 1.

## What was measured

On a private display of 1920x1080 with the window manager openbox, the session log on, the
tabs off, in the code of `19669cae7` (the source on this road is the same as at the
stamp's tree):

- the main window stood at 640x658, at +41+60 (the test home held one line,
  `untitled.sch 640x480+40+40`);
- a second schematic window was made (`xschem new_schematic create`), and
  `xschem fullscreen .x1.drw` was given twice (full screen with the bars, then the
  drawing area alone);
- the `update` after the second one did not come back for between 4 seconds and four
  minutes (four starts: 37 s, 90 s, 100 s and 283 s for the whole suite, against 33 s with
  an empty test home). In that time, counted by a trace on the `xschem` command: in each
  3 seconds about 438 each of Enter, FocusIn, Expose and Leave for the canvas of the main
  window and the same for the canvas of the second window, a change of the current window
  at each; the two windows swapped their order on the screen all the while; the session log
  did not grow. Then it ended by itself and the suite went on.
- In another start of the same kind the round ended early with the main window current
  in the place of the second one: the suite read the main window's state and its rows
  `K2327-W3` and `K2327-W4` were red.

## Tried by hand (17 December 2026)

In a designer's settings (the Cadence key set, `mouse_follows_focus` on, tabs on and off),
with real keys and a real pointer on a private display under openbox, at 1920x1080 and at
1366x768, one fresh xschem for each of 17 runs, in the code of `6852c6518`:

- **The road that brings it, 8 runs of 8**: a second schematic window (Ctrl-n with the tabs
  on, or File > `Open in new window` with the tabs off); `\` in it (full screen with the
  bars); the pointer moved to a place where the main window's sheet lies under it AND the
  second window at its own size does not reach; `\` again.
- **It does not come, 8 runs of 8**, where the pointer was put over the second window
  before the first `\` and left there (three places, tabs on or off, the main window small
  or not): that place is inside the second window's own size, to which the window comes back
  for the moment between the two halves of the second press.
- While it runs: 3.6 to 4.0 s of processor time in 5 s; the two windows swap their order;
  the main window is drawn over the full-screen sheet with its menu bar and toolbar blank;
  the Command window gains lines `window N activated: ...` (9796 in the one run left alone
  for 45 s, which had not ended by then).
- **What ends it**: a click (6 of 6), or the pointer moved to a place where the main window
  does not lie (2 of 2). In 2 of the 6 the click fell into the MAIN window, on top at that
  instant: it then was the current window, the third `\` and the next key acted there, and
  the second window stayed at full screen with no bars.
- **Beside it, 2 runs of 2 at 1920x1080** (not answered at 1366x768): the main window at
  full screen with a Waveforms window lying under it, the pointer where that window lies
  under and the main window's own size does not reach: no turns, the second `\` gives the
  sheet alone, and the third to sixth `\` do not bring the menu bar and the status bar
  back (the state read after each: 1, 0, 1, 0). Whether a press after the pointer is moved
  away brings them back was not tried.

## Measured again before the cure (18 December 2026, the code of `fcc8b7179`)

A designer's settings (the Cadence key set, `mouse_follows_focus` on), real keys and a real
pointer on a private display under openbox, one fresh xschem for each run.

- **The road of "Tried by hand", 4 runs of 4** (1920x1080 and 1366x768, each with the tabs on
  and off): in the 5 seconds after the second `\` the current window changed 1331, 2078, 1333
  and 2162 times, with 3.70 to 3.95 s of processor time; the pointer moved to where the main
  window does not lie ended it (2 of 2), a click ended it (2 of 2). In the two runs with the
  tabs on the MAIN window's own `fullscreen` read 2 afterwards, the main window standing at
  its own size with its bars.
- **A second window named while the main window is current** (1920x1080, the tabs off; the
  pointer resting in the main window's sheet): `xschem fullscreen .x1.drw` given three times
  stepped the MAIN window's `fullscreen` 1, 2, 0; at the second call the main window's menu
  bar and status bar went, at its own size; no window went to full screen; the second window
  was not touched. Nothing was said and xschem did not end. The key `\` typed in the second
  window (the keyboard put there by `focus -force`, the pointer left in the main window's
  sheet, the main window current) did the same. `xschem fullscreen .x9.drw` (no such window)
  stepped the main window's `fullscreen` and said nothing. `xschem fullscreen` with no name
  while the second window was current sent the MAIN window's frame to full screen and stepped
  the second window's `fullscreen`; with each window's `fullscreen` brought back to 0 by its
  own command the main window still stood at full screen.
- **The main window at full screen over a Waveforms window** (after a run of ASE-L; the
  pointer where that window's drawing area lies under and the main window's own size does not
  reach). The main window was the current window before and after every press: each press
  read and wrote the main window's own `fullscreen`. What made it wrong is in "The road",
  point 5.
  - 1920x1080, the pointer left there: after the presses 2 to 6 the main window's
    `fullscreen` read 0, 1, 0, 1, 0, and the bars never came back.
  - 1920x1080, the pointer moved to where the Waveforms window does not lie before the third
    press: 1, 2, and at the FIFTH press 0 with the bars back.
  - 1366x768: the main window's own size (1307x660) covers the Waveforms window's drawing
    area, so the place does not exist as the windows come up, and the bars are back at the
    third press. With the Waveforms window dragged down by its title bar first, the pointer
    over the main window's lower bars where that window's drawing area lies under: after the
    second press the Waveforms window was the current one, and the presses 3 to 6 changed
    nothing (by the code, the key is the viewer's while the pointer rests in its window):
    the sheet stayed alone on the screen with no menu to leave by.

## The road

Points 1 and 4 are read in this tree's code. Point 2 is what openbox does with a window at
full screen; here it was seen only as the swap of the two windows' order. Point 3 puts the
two together and fits the counts; it was not shown step by step. Point 5 is read in the
code and fits what the presses read.

1. `mouse_follows_focus` is on by default: the pointer picks the window. At an Enter of a
   canvas that does not show the current window, `handle_window_switching()` makes that
   window current and gives its canvas the keyboard (`focus <canvas>`).
2. openbox keeps a window at full screen above the others only while it has the keyboard.
   When another window takes the keyboard, the full-screen window goes under it.
3. So with the pointer at a place that lies in both windows: an Enter of the main window
   that is already out of date gives the main window the keyboard; the full-screen window
   goes under it; that makes an Enter of the main window again and a Leave of the other;
   meanwhile an Enter of the second window, also out of date, gives IT the keyboard, and
   it comes up again. Each turn makes the event that starts the next one. It ends when the
   two turns happen to fall together.
4. The second step started it: `toggle_fullscreen()` took the window out of full screen and
   put it back at once (`window_state(...)` twice), and for a moment the window that lay
   under the pointer was the other one.
5. With the tabs on, the way back to the main window goes through `switch_tab()`, which
   hands the state of the window it leaves (`fullscreen`, the note of the bars taken off) to
   the tab it goes to, as it must between two tabs of one window. Coming from a window of
   its own (a Waveforms window, a window made with Ctrl-n) it wrote THAT window's state over
   the main window's: the main window stood at the drawing area alone with its state reading
   0, and the next press had no bars to put back.

## What is done now

The choices below were taken by the session under the user's standing words of 11 December
2026 ("keep following your recommendation on any decision point"); the user can overrule
them. Points 3 to 5 were added on 18 December, after a second reading of points 1 and 2.

1. **The step from full screen with the bars to the drawing area alone keeps the window at
   full screen.** `toggle_fullscreen()` (`src/xinit.c`) no longer takes the window out of
   full screen and puts it back on that step; the bars that go change the drawing area's
   size by themselves. Why the pair was there the history does not say (it is older than
   the two commits of September 2022 that added the full zoom after it, and stood in the
   function when it was moved in November 2021). Measured before and after the change,
   under openbox and with no window manager, at 1920x1080 and at 1366x768: after the step
   the window, the drawing area (the whole screen under openbox), the zoom and the origin
   are the same, and a full zoom given then changes nothing. One thing differs: the count of
   full zooms still owed to a size event reads 0 after the step where it read 1.
2. **The key and the command act on their own window** (the option `current` of the third
   question that stood here). The key `\` typed in a schematic window makes that window the
   current one first, wherever the pointer rests (`handle_window_switching()`,
   `src/callback.c`: the full-screen key is the one key that does not leave the choice to a
   pointer resting in the current window's sheet). `xschem fullscreen <window>` makes the
   window named current first, by the door every change of window uses; with no name it acts
   on the current window. A name that is no window of the session is refused and changes
   nothing:

       xschem fullscreen: '.x9.drw' is not a window of this session (`xschem tab_list` lists them); nothing changed

   The main window's name `.drw` is a window of every session. A session with one window
   keeps no list of windows until a second one or a tab is made, and on the first cut of
   this point the name was looked up in that list: the entry View > `Fullscreen` of the main
   window's bar (its command is `xschem fullscreen .drw`), `xschem fullscreen .drw` and
   `xschem fullscreen [xschem get current_win_path]` were refused there with the sentence
   above, the entry in Tk's error box. Now each of them steps (row G2345-O1).

   The entry View > `Fullscreen` of a window's own menu bar already made its window current
   when the menu was posted; it is as it was.
3. **A step that is refused says so, and raises no error.** Where the window cannot be made
   current (a command is under way in the current one, or a copy rides the pointer there)
   nothing is stepped in either window. On the first cut of point 2 the key said nothing
   then, and the command's error ended in Tk's error box where it came from the entry View >
   `Fullscreen` of the other window's bar. Now the key, the entry and the command all write
   one sentence in the status line of the window the step was asked for
   (`fullscreen_refused`, `src/xschem.tcl`, through `xschem::short_say` of issue 2321):

       Full screen was not changed: finish the command in hand or press Escape, then do it again

   followed by `; see the Command window` where that window exists; the Command window then
   holds the whole sentence. No box comes up and the command answers nothing. A pick made
   with a copy in hand in another window stays refused, as before. The sentence is held in
   the status line until the pointer next moves in that window; a step of that window that
   IS made takes it down where the line still shows it (`fullscreen_stepped`,
   `src/xschem.tcl`; row G2345-K5), so that a script or a log given again does not leave
   "was not changed" over a window that changed.
4. **A step leaves no window held current, and after the key the pointer decides again**
   (issue 2351). The step owed its full zoom by the count that also keeps a window that is
   being opened current: where no size event followed, a key typed in another window edited
   this window's sheet. The step now counts by itself; the size event of a window that owes a
   step its zoom is served in that window, with its own settings; and after the key the
   window whose sheet the pointer rests in is the current one again. At the step back it
   also has the keyboard, as after an Enter; at a step up the keyboard stays in the window
   the key was typed in, so that three presses walk one window on every display (issue
   2351).
5. **Each frame keeps its own step, bars and toolbar** (issue 2347): a tab gone to from a
   window of its own, a tab closed, a window or a tab made and a tab detached no longer hand
   one frame's state to another.

Measured after the change, in the same form as before it:

- the road of "Tried by hand", 4 runs of 4: 0 changes of the current window in the 5
  seconds, 0.01 s of processor time; the second window's `fullscreen` goes 1, 2, 0 and the
  main window's stays 0 (the same again after the keyboard was made to go with the pointer
  at the step back, point 4: 0 changes and 0.01 s, at 1920x1080 and at 1366x768);
- `xschem fullscreen .x1.drw` with the main window current, and the real key `\` typed
  three times in the second window while the pointer rests in the main window's sheet: the
  second window goes to full screen with its bars, to the drawing area alone, and back; the
  main window keeps its size, its state and its bars at every press. So under openbox and
  where the frame is left as it is (row G2345-K6); after the third press the main window,
  under the pointer, is the current one and has the keyboard;
- the main window at full screen over a Waveforms window: the bars are back at the third
  press, at 1920x1080 and at 1366x768 (the Waveforms window dragged down first). Where the
  pointer rests in the main window's sheet after the third press (at 1366x768; at 1920x1080
  with the pointer moved there before that press) the main window steps on and the bars are
  back at the sixth press too. With the pointer left where the Waveforms window lies
  (1920x1080) the main window no longer lies under it after the third press: the pointer
  rests in the Waveforms window, which is the current one and has the keyboard (point 4),
  and presses four to six are typed in it and step nothing. (Before point 4 the main window
  kept the keyboard there and stepped on.)

Not built: the wide cure (Open 2).

## A window made from a window at full screen (18 December 2026)

Seen on the landed code (`1a8d33112`): the main window stepped once by the full-screen key,
the pointer on its sheet, Ctrl-n with the Cadence keys. The new window was made UNDER the
main window, the keyboard stayed in the main window, and a click where the new window
should be landed in the main window. On the code before the landing (`ea6dd830d`) the same
keys bring the new window in front with the keyboard.

Why. `create_new_window()` sets `fullscreen` to 0 for the window it makes (issue 2347), so
`set_geom` no longer returns at once for a window made from a stepped window: it gives the
window the place remembered for its sheet and shows it there. A place remembered on a
larger screen fills this one; the window was shown at that size, over the pointer that
rested in the main window, and `size_new_window` made it smaller right after. That left the
pointer to the main window again, whose Enter took the current window and the keyboard
back; a window manager keeps a window at full screen that has the keyboard in front. The
proof: with `set_geom` made to return at once for a new window, as it did before, the
landed code brings the window in front with the keyboard. A window made from a window at
its own size was shown large and made smaller in the same way before this issue; there
the new window stayed in front and lost the keyboard.

The cure. The two doors that make a window (`create_new_window()`, `detach_tab()`) ask
`set_geom` for a place the window keeps (its third word): a place that would fill the
screen is given, before the window is shown, the size and place `size_new_window` gives
such a window (`size_new_window_geom`, one rule for both). The window is shown once, where
it stays; no Enter of another window follows. A window with no remembered place is shown
as before.

Rows `G2345-N1` to `G2345-N4` (real keys and a real pointer, a file of remembered places of
the suite's own with a place larger than the screen): Ctrl-n typed in the main window at
the first step and at the second, a real click at the new window's place, a tab taken out
of the main window at the first step. The tab's sheet is a file, and its place is
remembered under the file's whole path, as `set_geom` is asked for it (a sheet with no
file is remembered under its name): with the third word taken out of `detach_tab()`'s
call the row is red (the window the tab becomes is there, the main window is the current
one, has the keyboard and is in front).

## A press in the window the pointer rests in (18 December 2026, after the landing)

Seen on the landed code (`267adccb7`) on a display with NO window manager: after Ctrl-n the
new window is the current one and has the keyboard (the cure above); the pointer still
rests in the older window's sheet. A real click on a device there selected nothing, a drag
moved nothing, and with the key `w` typed first (it goes to the new window) two clicks on
the older window's sheet laid a wire in the NEW window's sheet (the Cadence keys). The
older sheet was never changed. Under openbox a click and a drag show none of it; a wheel
notch over the older window was lost there too (the zoom of neither sheet moved).

Why. `handle_window_switching()` made a window the current one at its Enter (the pointer
picks the window), at a key typed in it (issues 1720 and 2351), and for a repaint; not at
a press. A new window shown where the pointer is not brings no Enter, so the press in the
older window was carried out in the new window's sheet. A window manager that takes a
click to give the keyboard ends its grab with an Enter before the press, which is why
openbox hides it for a click and a drag; it leaves the wheel alone, so a wheel notch came
with no Enter there too. The hole is older than the cure above: a window made with no remembered
place (the Library Manager's Open in a new window, tabs off) had it on the code before
that cure too; before the cure Ctrl-n did not reach it, because the new window lost the
current window and the keyboard at once.

The cure. A press in a window that is not the current one makes its own window current
first, as a key does (`handle_window_switching()`: not while the current window is busy,
not with a copy in hand), and `callback()` reads the per-window settings again for it, as
for a key. Rows `G2345-N5` (a real click on a device of the main sheet: the main window is
the current one and the device is selected) and `G2345-N6` (the key `w`, then two clicks
on the main sheet: they act in the main window, no wire in the new sheet). The wheel, the
middle and the right button and a click with Shift or Control held act in their own window
in the same way: row `G2345-N7` (one real wheel notch over the main window zooms its sheet
and makes it the current one; red without the cure under openbox too). Row `G2345-N8`: with
a copy in hand in the new window a press in the main window does not take the current
window away, changes neither sheet and leaves the copy in hand.

What a press in the other window still does not do (each as before the cure):

- **A copy in hand in the current window.** A press in another window, with no Enter before
  it, is lost: nothing is selected there. The copy stays in hand and goes on when the
  pointer comes back; moved across by the pointer, it is put down in the other window as
  before. Left so on purpose: a press that took the current window away left the copy out
  of the pointer's reach.
- **A window in the first moments after it is made** (until it has had its first size):
  a press in another window is lost.
- **A blocking form of the current window is up** (the older property form, a text line's
  form): a press in another window is carried out in the first window: it answers the form
  as OK, or, with the form's tick for a new selection, selects in the first window's sheet
  at the place the pointer has in the other one. Read in the code, not driven.
- **The session log's next line for a move** can carry a word of the pressed window's
  earlier move (begun by hand or not, its wires taken along or not): three notes the log
  keeps are taken down in the window that WAS current, before the press makes its own
  window current, and the pressed window keeps its own from its last event. The sheets
  are right; the same holds for a key typed in another window since issue 1720. Not
  driven, not built: a change there touches every door of the session log.

## Limits

- Tried under openbox and with no window manager. A window manager that does not give the
  drawing area the rows of the bars while the window stays at full screen might leave a
  strip where the bars were; none was at hand to try.
- `xschem fullscreen <window>` typed or run by a script leaves the window it names the
  current one; only the key hands the choice back to the pointer (issue 2351).
- **A new window with no remembered place is shown as before**: at its natural size, and
  made smaller right after where that size fills the screen (a small screen). Where a
  window manager shows it under a resting pointer and the smaller size leaves the pointer
  outside, the Enter of the window it was made from can take the keyboard back, as on the
  code before this issue. Seen so by File > `Open selected schematic in new window` picked
  with the pointer in a window at full screen (the pointer rests at the entry's place):
  the new window comes under the main window, without the keyboard, on the code before
  this issue, on the landed code and after the cure above. Not cured.
- While a Waveforms window is the current one and the pointer rests in it, a key typed in a
  schematic window is the viewer's (`viewer_takes_foreign_key()`): the full-screen key does
  nothing then. And a key typed in the Waveforms window itself is not this key: see the
  third measurement above.
- A refused step is said in the status line and in the Command window only. The session's
  log keeps the text of a menu's entry or of a typed line as a live line, as for a step
  that was made; the refused key writes no line. A script that gives the command reads no
  error and an empty answer.
- **What `xschem fullscreen <window>` answers is not changed**: nothing, with no error,
  whether the step was made or refused. A script that has to know reads the window's
  `fullscreen` before and after.
- **A word too many is not refused**: `xschem fullscreen .drw extra` steps the window and
  raises no error. Older; left.
- The entry View > `Fullscreen` reads `fullscreen` before the command runs. Invoked without
  its menu having been posted while another window is current (no hand's road was found),
  it reads the other window's. Read in the code, not driven.
- A window comes back from full screen taller than it was, each round, under openbox (not
  where the frame is left as it is). Older, the same before these changes, and NOT cured
  here; measured on 18 December (the figures are in the receipt). Two things add rows. The
  menu bar is put back in the same step that asks the frame back, and the size event of the
  frame is read while the bar is still one row high: the window then keeps the bar's other
  rows as its own (the main window and a window of its own, tabs on or off). And a menu bar
  that takes two lines at the window's own width and one at the screen's adds its second
  line each round, by the key's three steps and by the entry's two alike. The key held
  takes the window's lower edge off the screen. One line that was tried takes the first of
  the two away and was NOT taken (`update idletasks` before the frame is asked back, so
  that the bars are packed first): the step back then sends two size events of the drawing
  area, the first at the screen's width while the window is still current, and that one
  spends the full zoom the step owes. The second, at the window's own size, finds nothing
  owed: where the pointer has made another window current by then the stepped window keeps
  drawing for the screen's width in its own smaller area (measured 2.5 seconds after the
  press, openbox: the area 640 wide, its context drawing for 1920), and where it stays
  current the sheet is left at the zoom of the full screen. That is issue 2351's fault
  again, so the cure of the growth has to pay the step's zoom at the LAST size event; it is
  Open 4.

## Open (the user's to decide)

1. DECIDE. **Is it reached on your own screen?** Under openbox a hand reached it by the
   road above, and no longer does. Options: `look` (one look by hand on a designer's own
   screen, by that road); `leave`.
2. DECIDE. **The wide cure**, not built: nothing measured asks for it now. Options: `stale`
   (an Enter that is out of date when it is handled, the pointer no longer over that canvas,
   changes no window and takes no keyboard; wide reach: suites and `switch_window` send
   made-up events to change the window, and each of them has to keep working); `fullscreen`
   (no window takes the keyboard at an Enter while a schematic window of this session is at
   full screen); `leave`.
3. DECIDE. **What this change chose by itself**: `xschem fullscreen` with no name acts on
   the current window (the other reading: on the main window); a name that is no window is
   refused with an error (the other: nothing done, nothing said); a step refused because the
   current window is busy raises no error and writes the sentence above (the other: an error
   for the command, so that a script learns it; the entry of a menu then needs a catch of its
   own). Options: `keep`; say which to turn.
4. DECIDE. **The window that grows at each round** (the last Limit). Options: `cure` (the
   window's own size is kept when it goes to full screen and given again once the frame is
   back; a matter of its own); `leave`.

## Tests

`tests/headless/test_fullscreen_own_window_2345.tcl` (the display arm; group L with the
session log). Row G2345-T1 forces the turns: a second window at full screen, the real
pointer where the main window's sheet lies under it and the second window's own size does
not reach, the second step; it counts the changes of the current window while the step
settles, and a bound of its own stops them (the pointer no longer picks the window) so that
the row is red and not a stall. It needs a window manager and names the one that is live.
Row O1, the first of the suite, is a session with one window and nothing else made yet: the
command with the main window's name, the entry of the main window's bar and the command
with the current window's name each step it.
Rows C, K, M: the command, the key and the menu entry, each reading the state, the bars and
the frame of BOTH windows; row K2 also holds that the window sent to full screen by the key
comes to the front under a window manager; row K6 types THREE real keys in the second
window with a device selected in each sheet: that window walks 1, 2, 0, the main window
keeps step 0 with its bars at every press, and after the third the main window has the
keyboard and Delete takes its device (with no window manager and under one); rows K3 and
K4 read the refusal: nothing stepped, no error, the sentence in the status line of the
window asked for; row K5: a step that is made takes that sentence down. Rows V: the main window at full screen over a window of its own,
six presses. Rows Z: the step itself. Rows X: a tab and a window closed at the drawing area
alone (the tab that stays shows that step and one step brings its bars back: issue 2347). Rows N: a
window made from the main window at full screen is the current one, has the keyboard and is
in front, and a real click at its place lands in it; a press in the older window while
the new one is the current one acts in the older window (rows N5, N6). Rows L: the session's log and that log given again in a fresh xschem.

The suite of issue 2327 keeps its pin of `mouse_follows_focus`: where the pointer rests on a
test's display is not that suite's to say.

`tests/headless/test_fullscreen_step_leaves_no_guard_2351.tcl` and
`tests/headless/test_fullscreen_state_belongs_to_frame_2347.tcl` hold the rows of points 4
and 5.
