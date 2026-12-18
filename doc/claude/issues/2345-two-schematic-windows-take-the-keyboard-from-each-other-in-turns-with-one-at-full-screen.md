# 2345 — two schematic windows take the keyboard from each other in turns when one is at full screen over the other and the pointer picks the window

**STAMP:** `v1 claim=open tree=24118009a stamped=2026-12-17 fix=none open=3`

Found on 17 December 2026, when the suite of issue 2327
(`tests/headless/test_key_setting_value_in_log_2327.tcl`) was started with a test home
that remembered a small size for the main window. Older than that issue: the code on this
road is `handle_window_switching()` (`src/callback.c`) and `toggle_fullscreen()`
(`src/xinit.c`), and issue 2327 changed only the bar that `toggle_fullscreen()` puts back.
Rows `K2327-W3` and `K2327-W4` of that suite were the first to put a second schematic
window at full screen.

**Not driven by a hand.** What follows was measured in a suite's start and read in the
code. Whether a designer's hand reaches it, and under which window managers, is Open 1.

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

- Measured under openbox only, on a display that no hand moves the pointer on.
- `xschem fullscreen <window>`, typed or run by a script while ANOTHER window is the
  current one, acts on the current window's state (`toggle_fullscreen()` reads the current
  window's own record for the bars and the state; the name it is given only picks which
  window's frame is asked for). The key `\` is not on that road: a key makes its window
  current first. By the code, not driven. See Open, 3.

## Open (the user's to decide)

1. DECIDE. **Is it reached by a hand?** A second schematic window, `\` twice in it, the
   pointer resting where the main window lies under it. Options: `look` (one look by
   hand, in a designer's own settings and on their own screen); `leave` (a written limit
   until somebody meets it).
2. DECIDE. **The cure**, not built. Options: `stale` (an Enter that is out of date when it
   is handled, the pointer no longer over that canvas, changes no window and takes no
   keyboard; wide reach: suites and `switch_window` send made-up events to change the
   window, and each of them has to keep working); `fullscreen` (no window takes the
   keyboard at an Enter while a schematic window of this session is at full screen);
   `leave`.
3. DECIDE. **`xschem fullscreen <window>` for a window that is not current.** Options:
   `current` (the command makes that window current first); `refuse` (one sentence that
   names the cure); `leave`.

## Tests

No row forces the turns yet. A row for a cure has to put a second window at full screen
with the pointer over the main window's place and count the changes of the current
window during the `update` that follows; on the code as it stands that count does not end
by itself in the time a row may take.
