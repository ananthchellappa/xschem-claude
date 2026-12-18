# 2347 — the full-screen step and the bars a step took off were handed from one window to another

**STAMP:** `v1 claim=fixed tree=fcc8b7179 stamped=2026-12-18 fix=taken open=2`

Found on 18 December 2026 on the road of issue 2345 (its builder's F1 to F3, the second
reading's F1 and F4). Older than that issue. One family: the state of a window's frame was
kept as if every window had the same frame.

## What a designer saw

- The main window shows its drawing area alone (two presses of `\`). The pointer goes to
  another window and comes back. **Three presses of `\` are needed for the bars**, and two
  of them show nothing.
- A second window is at full screen with its bars. The main window is made current
  (Alt-Tab). Its first `\` takes it **straight to the drawing area alone**.
- A tab is closed while the main window shows the drawing area alone: the tab that stays
  has no bars, and three presses bring them back.
- A window is made (Ctrl-n) while the main window shows the drawing area alone: the new
  window has its bars but **no toolbar**, and its first `\` shows nothing.
- With no window manager, after issue 2345's change: two presses in the main window, the
  pointer to another window and back: the bars are back at the FIFTH press (the third
  before that change).

## The road

Three things say how a frame stands: the step (the Tcl variable `fullscreen`, kept per
context), the bars the step took off (`xctx->menu_removed`) and the toolbar
(`toolbar_visible`, kept per context). The main window's frame is shared by its tabs; a
window of its own (a second window, a detached tab, a Waveforms window) has its own.

- `switch_tab()` (`src/xinit.c`) handed the three from the context that was LEFT to the tab
  gone to ("should be unique for all tabs"). Right from a tab; from a window of its own the
  tab was given that window's.
- `create_new_window()` gave the new window the main window's `menu_removed`, and the new
  window's variables were those that stood when it was made: the step and the toolbar of
  the window it was made from. `set_geom` (`src/xschem.tcl`) gives a window no place of its
  own while `fullscreen` is not 0.
- `create_new_tab()` gave the new tab the FIRST tab's `menu_removed`, which is the frame's
  only while the first tab is the one in front.
- `destroy_tab()` brought the tab that stays back with the three it had when it was last
  left.
- `detach_tab()` built the detached window's bars and saved its settings with the
  variables of the context that was current.

## What is done now

The three belong to a frame. `main_frame_state()` (`src/xinit.c`) gives the main window's
while a window of its own is current: those of the tab in front, as that tab was saved.

1. `switch_tab()`: left from a tab, the three are handed on as before. Left from a window of
   its own, the tab takes the main window's (the tab in front's); where the tab gone to is
   the tab in front, its own are what comes back with it.
2. `create_new_window()`: the new window begins with its bars, at step 0, with the toolbar
   of the window it was made from (the one a step took off there counts as on). Its place
   is set as for a window at its own size. A remembered place that would fill the screen
   is given the smaller size `size_new_window` gives before the window is shown, not
   after: shown large first, the window lost the keyboard to the window it was made from
   (issue 2345, "A window made from a window at full screen"; rows `G2345-N1` to `G2345-N4`).
3. `create_new_tab()`: the new tab takes the main window's state: that of the tab it was
   made from, or of the tab in front where a window of its own was current.
4. `destroy_tab()`: the tab that stays takes the three of the tab that closes.
5. `detach_tab()`: the detached window begins with its bars, at step 0, with the toolbar.
   The main window's step and its bars stay with the main window: with the tab that was
   current where the detached tab was behind, and with the tab that comes in front where
   the detached tab was the one in front. That holds where the tab in front is the current
   one (the step went with it into its new window while the main window read 0 behind a
   frame at full screen) and where a window of its own is current (the main frame's state
   is then in that tab's saved record: it was written over, and the main window read 0
   behind a frame at full screen, three steps to its bars); the window that is current
   keeps its own.
6. `store_geom` (`src/xschem.tcl`), which remembers a window's place for the next session
   (issue 2339), leaves a window that is at full screen alone: the place it has there is
   the screen's, and the next session began at the screen's size with the step at 0, so
   that "its own size" was the screen's from then on. The place remembered before stays.

Who else reads the three, looked at and left: `toggle_fullscreen()` (the current window's);
the entry View > `Fullscreen` (`if {$fullscreen == 1} {set fullscreen 2}`: the window's own
step now, so the main window's first pick is its first step while a second window is at
full screen); the tick View > Show > `Show Toolbar` and the build of a window's bars
(`toolbar_visible`: a window made at the drawing area alone now has the tick and the
toolbar).

Measured (`tests/headless/test_fullscreen_state_belongs_to_frame_2347.tcl`, by commands, the
tabs on, openbox and no window manager, 1920x1080 and 1366x768; the code before in
brackets):

| road | after | [before] |
|---|---|---|
| the main window at the drawing area alone, a visit to a window of its own and back | reads step 2, the bars off; 1 step to the bars | [reads 0, the bars off; 3 steps] |
| a window of its own at full screen with its bars, the main window made current | reads 0 | [reads 1] |
| from a window of its own straight to a tab that was not in front | reads 2; 1 step | [reads 0; 3 steps] |
| a tab made from a tab that is not the first, at the drawing area alone | reads 2; 1 step | [4 steps, and the toolbar did not come back] |
| a tab detached while the main window shows the drawing area alone | a window with its bars and its toolbar, step 0; its first step is full screen | [step 2, no toolbar; its first step showed nothing] |
| a tab detached while it is the one in front (itself current, or a window of its own current), the main window at full screen with its bars / at the drawing area alone | the detached window: its bars and its toolbar, step 0, its first step is full screen; the main window keeps its step: 2 steps / 1 step to its own size with its bars | [the detached window read step 1 / 2; the main window read 0 behind a frame at full screen: 3 steps, the first showed nothing] |
| a session ended at full screen with the bars / at the drawing area alone (openbox), the next one | starts at the place the window had before its steps | [started at the screen's size, 1920x1050 / 1920x1080, with the step at 0] |
| a tab closed at the drawing area alone | reads 2; 1 step | [reads 0; 3 steps] |
| a window made while the main window shows the drawing area alone | its bars and its toolbar, step 0, its place set at step 0; its first step is full screen | [step 2, no toolbar, its place set at step 2; its first step showed nothing] |
| a window made from a window of its own that shows its drawing area alone | its bars and its toolbar, step 0 | [it read the step of the window it was made from] |
| the frame left as it is, a real pointer: two presses in the main window, the pointer to the second window and back | the bars are back at the third press | [after the visit it read 0 with the bars off; after the third press 1, the bars still off] |

## Limits

- **`xschem new_schematic destroy_all` typed** (every tab closed at once, as Quit does
  before it ends) hands nothing: the tab that stays comes back with what it had. Quit ends
  the session; the typed command was not driven.
- **A tab detached, or a window made, takes the toolbar of the context that is current**
  when it is made. Where that is a window of its own with its toolbar off, the new one has
  none.
- **A Waveforms window as the other window** was driven by a hand's road (the main window
  at full screen over a Waveforms window, at 1920x1080 and at 1366x768): the main window
  steps 1, 2, 0 and has its bars back at the third press, and the Waveforms window's own
  step reads 0 throughout. An ASE-L session window was up on that road; it shows no sheet
  and holds no step, and it was not driven as the window under the pointer.
- **A session ended at a step remembers the place that was remembered before.** A window
  moved or sized and then stepped, with the session ended at the step, starts next time
  where it was remembered last (at its last close at its own size), not where it was moved
  to. A sheet never remembered before is not remembered by a session that ends at a step.
- **Where the frame is left as it is** (no window manager) the frame is never at full
  screen, and `store_geom` saves as it did.
- A window comes back from full screen taller than it was: issue 2345's Limits.

## Open (the user's to decide)

1. Whether a new window made while another shows its drawing area alone is to begin at its
   own size with its bars (built), or as the window it was made from stands.
2. A look: the first road of the table above by a hand (the pointer, not a command).

## Tests

`tests/headless/test_fullscreen_state_belongs_to_frame_2347.tcl` (a display suite; every row
a `skip:` with no display): rows `G2347-T1` to `G2347-T12` by commands (`T10`: the tab
detached while in front and current; `T12`: the same while a window of its own is current;
`T11`: a toolbar switched off in a window made at the drawing area alone stays off through
its steps), `G2347-G1` (the remembered place, two starts made by
`store_geom` in a folder of the suite's own), `G2347-N1` with a real pointer where the frame
is left as it is. Row `G2345-X1` of
`tests/headless/test_fullscreen_own_window_2345.tcl` holds the closed tab at one step.
