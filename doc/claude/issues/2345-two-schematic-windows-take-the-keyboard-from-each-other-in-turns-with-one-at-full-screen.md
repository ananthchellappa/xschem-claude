# 2345 — two schematic windows take the keyboard from each other in turns when one is at full screen over the other and the pointer picks the window

**STAMP:** `v1 claim=open tree=24118009a stamped=2026-12-17 fix=none open=3`

Found on 17 December 2026, when the suite of issue 2327
(`tests/headless/test_key_setting_value_in_log_2327.tcl`) was started with a test home
that remembered a small size for the main window. Older than that issue: the code on this
road is `handle_window_switching()` (`src/callback.c`) and `toggle_fullscreen()`
(`src/xinit.c`), and issue 2327 changed only the bar that `toggle_fullscreen()` puts back.
Rows `K2327-W3` and `K2327-W4` of that suite were the first to put a second schematic
window at full screen.

**A hand reaches it under openbox** (tried on 17 December 2026, below). What your own
window manager or X server does with it is Open 1.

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

## The road

Point 1 and point 4 are read in this tree's code. Point 2 is what openbox does with a
window at full screen; here it was seen only as the swap of the two windows' order. Point 3
puts the two together and fits the counts; it was not shown step by step.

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
4. The second `xschem fullscreen` starts it: `toggle_fullscreen()` takes the window out
   of full screen and puts it back at once (`window_state(...)` twice), and for a moment
   the window that lies under the pointer is the other one.

## What is done now

Nothing in the product. The suite of issue 2327 runs its round in a second window with
`mouse_follows_focus` off and puts the setting back after it, as other suites of windows
pin it: where the pointer rests on a test's display is not the suite's to say.

## Limits

- Tried under openbox only.
- `xschem fullscreen <window>`, typed or run by a script while ANOTHER window is the
  current one, acts on the current window's state (`toggle_fullscreen()` reads the current
  window's own record for the bars and the state; the name it is given only picks which
  window's frame is asked for). The key `\` IS on that road where the window that is
  current at that instant is another one and the pointer lies in that other window's place
  (the bars that do not come back, above): there a key does not make its own window current
  first. See Open, 3.

## Open (the user's to decide)

1. DECIDE. **Is it reached on your own screen?** Under openbox a hand reaches it by the
   road above. Options: `look` (one look by hand on a designer's own screen, by that road);
   `cure` (cured whatever that look says).
2. DECIDE. **The cure**, not built. Options: `stale` (an Enter that is out of date when it
   is handled, the pointer no longer over that canvas, changes no window and takes no
   keyboard; wide reach: suites and `switch_window` send made-up events to change the
   window, and each of them has to keep working); `fullscreen` (no window takes the
   keyboard at an Enter while a schematic window of this session is at full screen);
   `leave`.
3. DECIDE. **The full-screen key and `xschem fullscreen <window>` where another window is
   the current one.** Options: `current` (the window the key was typed in, or the window
   named, is made current first); `refuse` (one sentence that names the cure); `leave`.

## Tests

No row forces the turns yet. A row for a cure has to put a second window at full screen
with the pointer over the main window's place and count the changes of the current
window during the `update` that follows; on the code as it stands that count does not end
by itself in the time a row may take.
