# 2351 — a full-screen step kept its window the current one where no size event followed, and a key typed in another window edited its sheet

**STAMP:** `v1 claim=fixed tree=fcc8b7179 stamped=2026-12-18 fix=taken open=2`

Found on 18 December 2026 by the second reading of issue 2345, on that issue's road. Older
than issue 2345: the same on the code before it. It depends on the screen: it is grave where
the window manager leaves a window's frame as it is when the full-screen key asks for full
screen (or where there is no window manager), and milder where the frame does change.
Whether your own X server is such a screen is Open 1.

## What a designer saw

Two schematic windows side by side, a device of the first window's sheet selected. ONE press
of `\` in the first window. On a screen that leaves the frame as it is, nothing changes to
the eye. Then the pointer and the keyboard go to the second window, and the Delete key is
typed there: **the device selected in the FIRST window's sheet is deleted.** The title, the
status line and every key follow the first window, whatever the pointer does, until the next
press of `\` or a change of that window's size.

Where the frame does change (openbox), the same thing lasts for a moment only, but it is
left standing in one place: at the step BACK to the window's own size the window shrinks, the
pointer comes to rest on another window's sheet, and that window does not become the current
one. The keyboard and the keys stay with the window that shrank.

And one thing issue 2345 made: the key typed in a window that is not current makes that
window current also while the pointer rests in another window's sheet. Where the frame is
left as it is the pointer then rests in a sheet that is not the current one: a click on it
was dropped (tabs off) or picked a device of the OTHER window's sheet (tabs on).

## What was measured before the cure (18 December 2026)

Script probes with real keys and a real pointer (XTEST) on a private Xvfb, the second
reader's `sp.tcl` and one section more (`back`); records in the batch's folder, named in the
receipt (`doc/claude/left_1915_batch/receipts/R15-G-fix.md`). "Before" is `fcc8b7179`; "the
first cut" is issue 2345's change on it. The sheets are two of the examples (117 and 50
devices); the main window 800x600, the second 700x500 beside it; 1920x1080.

| road | Before | the first cut of issue 2345 |
|---|---|---|
| no window manager, tabs on: a device of the main sheet selected by a click; ONE `\` in the main window; the pointer and the keyboard into the second window's sheet; the Delete key | the main window stays current; the main sheet has 116 devices, `modified` 1 | the same |
| the same with a click in the second window before the Delete key | the click takes the selection off the main sheet's device; nothing is deleted | the same |
| no window manager: the pointer rests on a device of the main sheet, the keyboard is in the second window, `\`; then a click where the pointer rests | the MAIN window's state steps (issue 2345); the click selects in the main sheet | the second window is current: with the tabs off the click selects nothing in either sheet; with the tabs on it selects a device of the SECOND sheet |
| openbox, tabs on: a device of the main sheet selected; three presses in the main window, the pointer moved meanwhile to where the second window's sheet shows afterwards | (the road is taken by issue 2345's own fault there) | after the third press the pointer is over the second window's sheet and the main window is current with the keyboard; the Delete key deletes the main sheet's device (117 to 116), `u` puts it back |

## The road

`toggle_fullscreen()` (`src/xinit.c`) set `xctx->pending_fullzoom` to 1 on each of its three
steps, so that the size event that follows gives the sheet its full zoom (`resetwin()` spends
the count). That count is also the mark of a window that is being opened: while it reads 1,
`handle_window_switching()` (`src/callback.c`) makes no other window current — no Enter, no
FocusIn and no key of another window is followed. The guard was made on 27 September 2025
(`e8d29c9b4`, "avoid context switching when opening a new window until new window creation
finished") for `create_new_window()`, whose own `update` can deliver another window's event
in the middle of the making. A step opens no window, and where no size event follows it the
guard stood for good.

Under openbox a size event does follow, but the Enter of the window the pointer comes to
rest on arrives BEFORE it (the frame shrinks at once; the drawing area is resized a moment
later) and was dropped by the guard.

## What is done now

Three places, all on this road.

1. **A step's zoom is owed by a count of its own.** `toggle_fullscreen()` sets
   `xctx->step_fullzoom`; `resetwin()` spends it where it spends the other, with one full
   zoom for both. `pending_fullzoom` is set only where a window is opened
   (`create_new_window()`, `newwin_defer_fullzoom` in `src/xschem.tcl`, the start), and the
   guard reads it as before. No timer.
2. **The size event of a window that owes a step its zoom is served in that window, with
   that window's own settings.** With the guard gone the pointer can take the context away
   before the size event comes; a size event is carried out in the current window whatever
   drawing area it came through, so the window that shrank kept the drawing area and the
   zoom of the full screen in its smaller frame (measured with the first place alone, tabs
   off: the main window 800 wide, its context drawing for 1920). Now such an event visits
   its own window for the moment (`handle_window_switching()`), there and back by the switch
   a real change of window makes (`switch_window()` with the window's Tcl settings; the kind
   `switch_visit` of `new_schematic()`), so the sheet is drawn with its own grid, colours and
   centring. Only while the current window is busy is it the visit of an Expose, which
   carries no settings (a Limit below).
3. **After the full-screen key the pointer decides again; at the step back the keyboard
   goes with it.** At the end of the key's turn through `callback()`, if the pointer rests
   in the sheet of another window of the session, that window is the current one again.
   Idle only; never away from a copy in hand; only with `mouse_follows_focus` on. This is
   issue 1720's rule ("the pointer decides while it rests in a sheet") kept for every key
   but the moment of the step itself.
   - **At the step back** (the step that ends at 0) the window is made current by the code
     of an Enter (`handle_window_switching()` is given an Enter of that sheet): it is
     current and has the keyboard, as it has after the pointer comes into it, so the window
     whose title bar is active is the one the next keys act in.
   - **At a step up** (to 1 or to 2) the window under the pointer is made current alone and
     the keyboard stays in the window the key was typed in, on every display: the next press
     is meant for that same window. Three presses walk ONE window to full screen, to the
     drawing area alone and back, also where the frame is left as it is and the pointer
     never leaves the other window's sheet. (With the keyboard handed over after every
     press, the second press there stepped the OTHER window: after three presses the window
     typed in stood at step 1 and the other one at step 2 with its bars off. And under
     openbox, which keeps a full-screen window in front only while it has the keyboard, the
     window just sent to full screen went BEHIND the other one.)
   - **A window that is still being opened is not left** (`pending_fullzoom` reads 1): the
     key typed in a new window in the first moments after it was made (about a fifth of a
     second here) stepped it and made the window under the pointer current, the new
     window's fit then found another window current and never ran, and the mark of "being
     opened" stood for good: no Enter of the first window was followed any more, and a key
     typed there edited the NEW window's sheet. Now such a key leaves the new window
     current: its fit runs, and the pointer picks a window again when it next comes into a
     sheet.

Measured after (real keys and a real pointer on a private Xvfb, 1920x1080 and 1366x768; no
window manager unless said; the main sheet has 117 devices, the second 50):

- ONE `\` in the main window, the pointer into the second window: the second window is
  current and has the keyboard. With nothing selected there the Delete key deletes nothing
  in either sheet (117 and 50); with a device selected there it deletes that device (50 to
  49) and the main sheet keeps its 117.
- `\` typed in the second window while the pointer rests on a device of the main sheet: the
  second window takes its step up, the main window is current again and the keyboard stays
  in the second window; a click where the pointer rests selects the device of the main
  sheet (tabs off and tabs on), nothing of the second sheet.
- Three real `\` with the keyboard in the second window and the pointer resting in the main
  sheet, a device selected in each sheet (no window manager and openbox): the second window
  walks 1, 2, 0, the main window keeps step 0 with its bars at every press; after the third
  the main window is current and has the keyboard, and Delete typed then takes the device
  selected in the MAIN sheet.
- openbox, the step back with the pointer where the second window's sheet shows, a device
  selected in each sheet: the second window is current and has the keyboard. The Delete key
  deletes the device selected in the SECOND sheet (50 to 49), `u` puts it back; a click
  selects there; `w` starts a wire there. The main sheet has its 117 all along, and it
  draws for its own 800-wide drawing area at its full zoom, with the tabs on and off.
- The main window's grid on and the second window's off, the same step back: every read of
  the grid setting made while the main sheet is drawn finds it on (before: the reads made
  for the size event found it off, and the main sheet stood without its grid until its
  next redraw).
- A new window made from the main one (the pointer in the main sheet) and `\` typed in it
  at once, and 80 thousandths of a second later: the new window stays current with the
  keyboard, its fit runs (the mark of a window being opened reads 0 a fifth of a second
  after the door, and 0 four seconds later). Typed 150 thousandths and more after the
  door's last event, the fit has run: the main window, where the pointer rests, is current
  with the keyboard. (Before: the mark stood at 1 for good, and Delete typed in the main
  window deleted a device of the new window's sheet.)

## Limits

- **Between two presses of the key (after a step up) the keyboard and the current window
  can be in two windows**: the window under the pointer is current, the keyboard is in the
  window the key was typed in. That is the state before this change, and the state before
  any press whenever the keyboard and the pointer are in two windows; a key typed then acts,
  by issue 1720's rule, in the sheet the pointer rests in. Under a window manager the
  window sent to full screen covers the pointer and it does not arise.
- **The window that is given the keyboard at the step back is not raised**, as after an
  Enter: where the two windows overlap, the one with the keyboard lies partly under the
  other until a click. Not driven with windows that overlap.
- **A size event that arrives while the current window is busy** (a box that waits, a
  command in hand) is served as an Expose is: in its own window, with the settings of the
  window that is current then (the grid shown or not, hidden texts, the centring of a full
  zoom). Where the two windows differ in one of them the window that shrank shows the
  other's until its next redraw. Not driven.
- **A zoom that no size event collected is still owed.** Where the frame is left as it is,
  the first step is followed by no size event; the full zoom it owes is given at that
  window's next size event, whenever that is (before this change the same, by the other
  count). The second and third steps change the drawing area by the bars and collect it.
- **The first step can leave the sheet a little off its full zoom** where a second size
  event follows the one the zoom was given at (a bar that wraps at the new width). Older;
  the suite's row holds the zoom within a twentieth and prints the three ratios.
- **`xschem fullscreen <window>` typed** leaves the window it names current, as every typed
  `xschem new_schematic switch` does, also while the pointer rests in another sheet: a click
  made there before the pointer moves is dropped (tabs off) or picks in the named window's
  sheet (tabs on). Only the key hands the context back to the pointer.
- **With `mouse_follows_focus` off** the window that has the keyboard is the current one;
  nothing here changes that setting's roads, and they were not driven.
- **Only openbox and no window manager were tried**, at 1920x1080 and 1366x768.

## Open (the user's to decide)

1. **A look on your own screen.** Two schematic windows side by side; ONE `\` in the first.
   Does it cover the screen? If it does not: move the pointer into the second window and
   look at which window's title the status line and the keys follow. It should be the second.
2. **After the key, the window under the pointer is current again, and at the step back
   it has the keyboard** (the third place). The other way would be a click that makes its window current; issue
   1720's file records that as not owed and not planned.

## Tests

`tests/headless/test_fullscreen_step_leaves_no_guard_2351.tcl` (a display suite; every row a
`skip:` with no display). Groups N and P need a frame that is left as it is: with no window
manager (`AUDIT_WM=none`) that is every frame; under a window manager the suite takes its
two windows out of the window manager's hands for those rows. Groups B and S and row Z1
need a window manager; row O2 needs none (under one the new window covers the pointer). Row
O1 holds what the guard is for: a window that is being opened stays current through another
window's Enter. Row O2 holds the third place's last case (the key typed right after the
door). Rows P1 and P3 hold what ONE press up does where the frame is left as it is (the
pointer's window current, the keyboard where the key was typed), rows B1, B2 and B4 the
keyboard going with the pointer at the step back under a window manager, with a device
selected in each sheet. Row S1 holds the second place's settings: a read trace on the grid
setting sees every read the drawing of the main sheet makes. The walk of three REAL keys,
with the keyboard at each press and after the step back, is row G2345-K6 of
`tests/headless/test_fullscreen_own_window_2345.tcl`, with no window manager and under one
(there it holds the end of the step back inside the key's turn, so that the row does not
depend on when the window manager gives the frame back); row G2345-K2 there holds that the
window sent to full screen by one real key comes to the front. Rows G2345-N1 to G2345-N4
there hold that a window made from a window at a step is the current one with the keyboard:
the place it is given is the one it keeps, so no Enter of the window it was made from
follows its making (issue 2345, "A window made from a window at full screen"). The guard
of this issue is not changed by that cure.
